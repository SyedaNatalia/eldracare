import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_user.dart';

/// Backs signup / PIN login with real Firebase Auth + Firestore.
///
/// Pairing flow:
///   1. Guardian signs up → a unique pairingCode (e.g. "7K9-QXR2") is
///      generated and stored in both the guardian's user doc AND a top-level
///      `pairing_codes/{code}` doc pointing at the guardian's family doc id.
///   2. Person signs up → enters the guardian's pairing code.
///      The service looks up the code, finds the guardian's family doc,
///      writes the person into that same family doc, and cross-links both
///      records (linkedPersonName / linkedGuardianId).
///   3. The pairing code is NOT consumed — it stays active so the guardian
///      can share it again if needed, and can be regenerated from the profile.
class FirebaseAuthService {
  FirebaseAuthService._();
  static final FirebaseAuthService instance = FirebaseAuthService._();

  final _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;

  static const _kFamilyIdKey = 'session_family_id';
  static const _kRoleKey = 'session_role';

  CollectionReference<Map<String, dynamic>> get _families =>
      _db.collection('families');

  CollectionReference<Map<String, dynamic>> get _pairingCodes =>
      _db.collection('pairing_codes');

  // ─── Session persistence ─────────────────────────────────────────────────

  Future<void> _saveSession(String familyId, UserRole role) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kFamilyIdKey, familyId);
    await prefs.setString(_kRoleKey, role == UserRole.guardian ? 'guardian' : 'person');
  }

  Future<void> _clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kFamilyIdKey);
    await prefs.remove(_kRoleKey);
  }

  /// Returns saved (familyId, roleKey) or null if no session exists.
  Future<({String familyId, String roleKey})?> getSavedSession() async {
    final prefs = await SharedPreferences.getInstance();
    final familyId = prefs.getString(_kFamilyIdKey);
    final roleKey = prefs.getString(_kRoleKey);
    if (familyId == null || roleKey == null) return null;
    return (familyId: familyId, roleKey: roleKey);
  }

  /// Rehydrates AppUser from Firestore using saved session.
  Future<AppUser?> rehydrateSession() async {
    final session = await getSavedSession();
    if (session == null) return null;

    try {
      final snap = await _families.doc(session.familyId).get();
      if (!snap.exists) return null;

      final roleMap = snap.data()?[session.roleKey] as Map<String, dynamic>?;
      if (roleMap == null) return null;

      return AppUser.fromMap(roleMap);
    } catch (_) {
      return null;
    }
  }

  // ─── Pairing code helpers ────────────────────────────────────────────────

  /// Generates a human-typeable 8-char code like "7K9-QXR2".
  static String _generateCode() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789'; // no 0/O/1/I confusion
    final rng = Random.secure();
    final part1 = List.generate(3, (_) => chars[rng.nextInt(chars.length)]).join();
    final part2 = List.generate(4, (_) => chars[rng.nextInt(chars.length)]).join();
    return '$part1-$part2';
  }

  /// Writes a pairing code → familyId mapping to `pairing_codes` collection.
  Future<void> _registerCode(String code, String familyId) async {
    await _pairingCodes.doc(code).set({
      'familyId': familyId,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// Resolves a code to a familyId. Returns null if the code doesn't exist.
  Future<String?> _resolveCode(String code) async {
    final snap = await _pairingCodes.doc(code.toUpperCase()).get();
    if (!snap.exists) return null;
    return snap.data()?['familyId'] as String?;
  }

  // ─── Sign up ─────────────────────────────────────────────────────────────

  /// Guardian signup: creates a new family doc, generates a pairing code.
  Future<AppUser> signUpGuardian({
    required String name,
    required int age,
    required String phone,
    required String emergencyContact,
    required String address,
    required String pin,
  }) async {
    final credential =
        _auth.currentUser ?? (await _auth.signInAnonymously()).user;
    if (credential == null) {
      throw FirebaseAuthException(
          code: 'auth-failed', message: 'Could not start a session.');
    }

    final familyId = 'family_${DateTime.now().millisecondsSinceEpoch}';
    final code = _generateCode();

    final guardian = AppUser(
      uid: credential.uid,
      name: name,
      role: UserRole.guardian,
      id: 'CG-${DateTime.now().millisecondsSinceEpoch}',
      age: age,
      phone: phone,
      emergencyContact: emergencyContact,
      linkedPersonLabel: 'Person',
      linkedPersonName: '',
      linkedPersonPhone: '',
      address: address,
      pin: pin,
      pairingCode: code,
      linkedGuardianId: '',
    );

    await _families.doc(familyId).set({'guardian': guardian.toMap()});
    await _registerCode(code, familyId);
    await _saveSession(familyId, UserRole.guardian);

    return guardian;
  }

  /// Person signup: looks up guardian's pairing code and pairs with them.
  Future<AppUser> signUpPerson({
    required String name,
    required int age,
    required String phone,
    required String emergencyContact,
    required String address,
    required String pin,
    required String pairingCode,
  }) async {
    final credential =
        _auth.currentUser ?? (await _auth.signInAnonymously()).user;
    if (credential == null) {
      throw FirebaseAuthException(
          code: 'auth-failed', message: 'Could not start a session.');
    }

    final familyId = await _resolveCode(pairingCode.trim().toUpperCase());
    if (familyId == null) {
      throw Exception('invalid-pairing-code');
    }

    final familyDoc = _families.doc(familyId);
    final snap = await familyDoc.get();
    final guardianMap = snap.data()?['guardian'] as Map<String, dynamic>?;

    final person = AppUser(
      uid: credential.uid,
      name: name,
      role: UserRole.person,
      id: 'RES-${DateTime.now().millisecondsSinceEpoch}',
      age: age,
      phone: phone,
      emergencyContact: emergencyContact,
      linkedPersonLabel: 'Guardian',
      linkedPersonName: guardianMap?['name'] ?? '',
      linkedPersonPhone: guardianMap?['phone'] ?? '',
      address: address,
      pin: pin,
      pairingCode: '',
      linkedGuardianId: guardianMap?['uid'] ?? '',
    );

    // Write person into the guardian's family doc.
    await familyDoc.set({'person': person.toMap()}, SetOptions(merge: true));

    // Backfill guardian's linkedPersonName / linkedPersonPhone.
    if (guardianMap != null) {
      await familyDoc.set({
        'guardian': {
          'linkedPersonName': name,
          'linkedPersonPhone': phone,
        }
      }, SetOptions(merge: true));
    }

    await _saveSession(familyId, UserRole.person);

    return person;
  }

  // ─── Legacy unified signup (kept for any call-sites that still use it) ───

  Future<AppUser> signUp({
    required UserRole role,
    required String name,
    required int age,
    required String phone,
    required String emergencyContact,
    required String address,
    required String pin,
    String pairingCode = '',
  }) {
    if (role == UserRole.guardian) {
      return signUpGuardian(
        name: name, age: age, phone: phone,
        emergencyContact: emergencyContact, address: address, pin: pin,
      );
    } else {
      return signUpPerson(
        name: name, age: age, phone: phone,
        emergencyContact: emergencyContact, address: address, pin: pin,
        pairingCode: pairingCode,
      );
    }
  }

  // ─── Sign in ─────────────────────────────────────────────────────────────

  /// PIN login: searches across ALL family docs for a matching role + PIN.
  Future<AppUser?> signIn(UserRole role, String pin) async {
    final roleKey = role == UserRole.person ? 'person' : 'guardian';
    final snaps = await _families.get();

    for (final doc in snaps.docs) {
      final roleMap = doc.data()[roleKey] as Map<String, dynamic>?;
      if (roleMap != null && roleMap['pin'] == pin) {
        _auth.currentUser ?? await _auth.signInAnonymously();
        await _saveSession(doc.id, role); // ← familyId save karo
        return AppUser.fromMap(roleMap);
      }
    }
    return null;
  }

  Future<void> signOut() async {
    await _clearSession(); // ← session clear karo logout pe
    await _auth.signOut();
  }

  // ─── Pairing code regeneration ───────────────────────────────────────────

  /// Regenerates the guardian's pairing code. Deactivates the old one.
  Future<String> regeneratePairingCode(AppUser guardian) async {
    // Find which family doc belongs to this guardian.
    final snaps = await _families.get();
    String? familyId;
    for (final doc in snaps.docs) {
      final g = doc.data()['guardian'] as Map<String, dynamic>?;
      if (g != null && g['uid'] == guardian.uid) {
        familyId = doc.id;
        break;
      }
    }
    if (familyId == null) throw Exception('Family not found');

    // Delete the old code doc (best-effort).
    if (guardian.pairingCode.isNotEmpty) {
      _pairingCodes.doc(guardian.pairingCode).delete();
    }

    final newCode = _generateCode();
    await _families.doc(familyId).set(
      {'guardian': {'pairingCode': newCode}},
      SetOptions(merge: true),
    );
    await _registerCode(newCode, familyId);
    return newCode;
  }

  // ─── Profile updates ─────────────────────────────────────────────────────

  Future<bool> changePersonPin(String newPin) async {
    if (newPin.length != 4) return false;
    // Find person's family doc and update.
    final snaps = await _families.get();
    for (final doc in snaps.docs) {
      if (doc.data().containsKey('person')) {
        await doc.reference.set(
          {'person': {'pin': newPin}},
          SetOptions(merge: true),
        );
        return true;
      }
    }
    return false;
  }

  Future<void> updateProfile(AppUser updated) async {
    final roleKey = updated.role == UserRole.person ? 'person' : 'guardian';
    final snaps = await _families.get();
    for (final doc in snaps.docs) {
      final roleMap = doc.data()[roleKey] as Map<String, dynamic>?;
      if (roleMap != null && roleMap['uid'] == updated.uid) {
        await doc.reference.set({roleKey: updated.toMap()}, SetOptions(merge: true));
        return;
      }
    }
  }
}
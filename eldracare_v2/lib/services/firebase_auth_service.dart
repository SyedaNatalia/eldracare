import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_user.dart';

class FirebaseAuthService {
  FirebaseAuthService._();
  static final FirebaseAuthService instance = FirebaseAuthService._();

  final _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;

  static const _kFamilyIdKey = 'session_family_id';
  static const _kRoleKey = 'session_role';
  static const _kPersonIdKey = 'session_person_id';

  CollectionReference<Map<String, dynamic>> get _families =>
      _db.collection('families');

  CollectionReference<Map<String, dynamic>> get _pairingCodes =>
      _db.collection('pairing_codes');

  /// Subcollection of persons linked to one guardian's family doc.
  CollectionReference<Map<String, dynamic>> _personsCol(String familyId) =>
      _families.doc(familyId).collection('persons');

  // ─── Session persistence ─────────────────────────────────────────────────

  Future<void> _saveSession(String familyId, UserRole role, {String personId = ''}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kFamilyIdKey, familyId);
    await prefs.setString(_kRoleKey, role == UserRole.guardian ? 'guardian' : 'person');
    await prefs.setString(_kPersonIdKey, personId);
  }

  Future<void> _clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kFamilyIdKey);
    await prefs.remove(_kRoleKey);
    await prefs.remove(_kPersonIdKey);
  }

  /// Returns saved (familyId, roleKey, personId) or null if no session exists.
  Future<({String familyId, String roleKey, String personId})?> getSavedSession() async {
    final prefs = await SharedPreferences.getInstance();
    final familyId = prefs.getString(_kFamilyIdKey);
    final roleKey = prefs.getString(_kRoleKey);
    final personId = prefs.getString(_kPersonIdKey) ?? '';
    if (familyId == null || roleKey == null) return null;
    return (familyId: familyId, roleKey: roleKey, personId: personId);
  }

  /// Rehydrates AppUser from Firestore using saved session.
  Future<AppUser?> rehydrateSession() async {
    final session = await getSavedSession();
    if (session == null) return null;

    try {
      if (session.roleKey == 'guardian') {
        final snap = await _families.doc(session.familyId).get();
        if (!snap.exists) return null;
        final roleMap = snap.data()?['guardian'] as Map<String, dynamic>?;
        if (roleMap == null) return null;
        return AppUser.fromMap(roleMap);
      } else {
        if (session.personId.isEmpty) return null;
        final snap = await _personsCol(session.familyId).doc(session.personId).get();
        if (!snap.exists) return null;
        return AppUser.fromMap(snap.data()!);
      }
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
  /// Adds the person as a NEW doc in the guardian's `persons` subcollection —
  /// supports many persons under one guardian (the pairing code stays valid
  /// so it can be reused for additional persons).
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

    final personId = 'RES-${DateTime.now().millisecondsSinceEpoch}';
    final person = AppUser(
      uid: credential.uid,
      name: name,
      role: UserRole.person,
      id: personId,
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

    // Write person as its own doc inside the guardian's `persons` subcollection
    // — does NOT overwrite any previously linked person.
    await _personsCol(familyId).doc(personId).set(person.toMap());

    await _saveSession(familyId, UserRole.person, personId: personId);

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

  /// PIN login.
  /// Guardian: searches across ALL family docs for a matching PIN.
  /// Person: searches across ALL `persons` subcollections (collectionGroup)
  /// for a matching PIN — works no matter how many persons/guardians exist.
  Future<AppUser?> signIn(UserRole role, String pin) async {
    // Make sure we're authenticated BEFORE reading Firestore, otherwise
    // security rules (auth != null) reject the read with permission-denied.
    if (_auth.currentUser == null) {
      await _auth.signInAnonymously();
    }

    if (role == UserRole.guardian) {
      final snaps = await _families.get();
      for (final doc in snaps.docs) {
        final roleMap = doc.data()['guardian'] as Map<String, dynamic>?;
        if (roleMap != null && roleMap['pin'] == pin) {
          await _saveSession(doc.id, role);
          return AppUser.fromMap(roleMap);
        }
      }
      return null;
    } else {
      final snaps = await _db.collectionGroup('persons').get();
      for (final doc in snaps.docs) {
        if (doc.data()['pin'] == pin) {
          // doc.reference.parent is `persons`, .parent.parent is the family doc.
          final familyId = doc.reference.parent.parent!.id;
          await _saveSession(familyId, role, personId: doc.id);
          return AppUser.fromMap(doc.data());
        }
      }
      return null;
    }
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

  // ─── Linked persons (one guardian ↔ many persons) ────────────────────────

  /// Live list of every person linked to the CURRENTLY signed-in guardian.
  /// Used to power the "linked persons" dropdown on the guardian's profile,
  /// per-alert sender name/call, and the dashboard's call button.
  Stream<List<AppUser>> watchLinkedPersons() async* {
    final session = await getSavedSession();
    if (session == null || session.roleKey != 'guardian') {
      yield const [];
      return;
    }
    yield* _personsCol(session.familyId)
        .orderBy('name')
        .snapshots()
        .map((snap) => snap.docs.map((d) => AppUser.fromMap(d.data())).toList());
  }

  // ─── Profile updates ─────────────────────────────────────────────────────

  /// Changes the PIN for one specific linked person (picked from the
  /// guardian's linked-persons dropdown). Scoped to the CURRENTLY signed-in
  /// guardian's own family — never touches another guardian's persons.
  Future<bool> changePersonPin(String personId, String newPin) async {
    if (newPin.length != 4) return false;
    final session = await getSavedSession();
    if (session == null || session.roleKey != 'guardian') return false;

    await _personsCol(session.familyId).doc(personId).set(
      {'pin': newPin},
      SetOptions(merge: true),
    );
    return true;
  }

  Future<void> updateProfile(AppUser updated) async {
    final session = await getSavedSession();
    if (session == null) return;

    if (updated.role == UserRole.guardian) {
      await _families.doc(session.familyId).set(
        {'guardian': updated.toMap()},
        SetOptions(merge: true),
      );
    } else {
      final personId = session.personId.isNotEmpty ? session.personId : updated.id;
      await _personsCol(session.familyId).doc(personId).set(
        updated.toMap(),
        SetOptions(merge: true),
      );
    }
  }
}

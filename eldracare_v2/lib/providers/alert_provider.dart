// import 'dart:async';

// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';

// import '../models/alert_entry.dart';
// import '../models/app_user.dart';
// import 'auth_provider.dart';

// // ─── State ────────────────────────────────────────────────────────────────────

// class AlertState {
//   final List<AlertEntry> alerts;
//   final int unreadCount;
//   final bool isAutoSimulating;

//   const AlertState({
//     this.alerts = const [],
//     this.unreadCount = 0,
//     this.isAutoSimulating = false,
//   });

//   AlertState copyWith({
//     List<AlertEntry>? alerts,
//     int? unreadCount,
//     bool? isAutoSimulating,
//   }) {
//     return AlertState(
//       alerts: alerts ?? this.alerts,
//       unreadCount: unreadCount ?? this.unreadCount,
//       isAutoSimulating: isAutoSimulating ?? this.isAutoSimulating,
//     );
//   }
// }

// // ─── Notifier ─────────────────────────────────────────────────────────────────

// class AlertNotifier extends Notifier<AlertState> {
//   Timer? _autoTimer;
//   StreamSubscription<QuerySnapshot>? _firestoreSub;
//   int _idCounter = 0;

//   static final _db = FirebaseFirestore.instance;

//   /// Returns the Firestore alerts collection for the given family doc id.
//   static CollectionReference<Map<String, dynamic>> _alertsCol(String familyId) =>
//       _db.collection('families').doc(familyId).collection('alerts');

//   @override
//   AlertState build() {
//     ref.onDispose(() {
//       _autoTimer?.cancel();
//       _firestoreSub?.cancel();
//     });

//     // Watch auth state — when user changes, re-subscribe to their alerts.
//     ref.listen(currentUserProvider, (_, user) {
//       _subscribeToAlerts(user);
//     });

//     // Initial subscription
//     _subscribeToAlerts(ref.read(currentUserProvider));

//     return const AlertState();
//   }

//   String _nextId() =>
//       'alert_${DateTime.now().millisecondsSinceEpoch}_${_idCounter++}';

//   // ─── Firestore subscription ─────────────────────────────────────────────

//   Future<void> _subscribeToAlerts(AppUser? user) async {
//     _firestoreSub?.cancel();
//     _firestoreSub = null;

//     if (user == null) return;

//     // Resolve this user's family doc id.
//     final familyId = await _resolveFamilyId(user);
//     if (familyId == null) return;

//     _firestoreSub = _alertsCol(familyId)
//         .orderBy('timestamp', descending: true)
//         .snapshots()
//         .listen((snap) {
//       final loaded = snap.docs
//           .map((d) => AlertEntry.fromMap(d.data()))
//           .toList();
//       state = state.copyWith(alerts: loaded);
//     }, onError: (e, st) {
//       // ignore: avoid_print
//       print('ALERTS SUBSCRIPTION ERROR ==> $e');
//     });
//   }

//   /// Finds the family doc that contains this user's uid.
//   Future<String?> _resolveFamilyId(AppUser user) async {
//     try {
//       final roleKey = user.role == UserRole.guardian ? 'guardian' : 'person';
//       final snaps = await _db.collection('families').get();
//       for (final doc in snaps.docs) {
//         final roleMap = doc.data()[roleKey] as Map<String, dynamic>?;
//         if (roleMap != null && roleMap['uid'] == user.uid) return doc.id;
//       }
//     } catch (_) {}
//     return null;
//   }

//   // ─── Write alert (person raises, guardian sees) ─────────────────────────

//   Future<void> raiseAlert({
//     required AlertSeverity severity,
//     required AlertSource source,
//     required String title,
//     String? room,
//     required String note,
//   }) async {
//     final user = ref.read(currentUserProvider);
//     final entry = AlertEntry(
//       id: _nextId(),
//       severity: severity,
//       source: source,
//       title: title,
//       room: room,
//       timestamp: DateTime.now(),
//       note: note,
//     );

//     // Optimistically update local state immediately.
//     state = state.copyWith(
//       alerts: [entry, ...state.alerts],
//       unreadCount: state.unreadCount + 1,
//     );

//     // Persist to Firestore so guardian sees it in real time.
//     if (user != null) {
//       final familyId = await _resolveFamilyId(user);
//       if (familyId != null) {
//         await _alertsCol(familyId).doc(entry.id).set(entry.toMap());
//       }
//     }
//   }

//   // ─── Delete alert (swipe-to-delete) ─────────────────────────────────────

//   Future<void> deleteAlert(String alertId) async {
//     // Remove locally first for instant feedback.
//     state = state.copyWith(
//       alerts: state.alerts.where((a) => a.id != alertId).toList(),
//     );

//     final user = ref.read(currentUserProvider);
//     if (user != null) {
//       final familyId = await _resolveFamilyId(user);
//       if (familyId != null) {
//         await _alertsCol(familyId).doc(alertId).delete();
//       }
//     }
//   }

//   // ─── Mark read ───────────────────────────────────────────────────────────

//   void markAllRead() {
//     if (state.unreadCount == 0) return;
//     state = state.copyWith(unreadCount: 0);
//   }

//   // ─── Send Acknowledged to person ─────────────────────────────────────────

// Future<void> sendAcknowledged(String alertId) async {
//   final user = ref.read(currentUserProvider);
//   if (user == null) return;

//   final familyId = await _resolveFamilyId(user);
//   if (familyId == null) return;

//   try {
//     // Firestore mein acknowledged field update karo
//     await _alertsCol(familyId).doc(alertId).update({
//       'acknowledged': true,
//       'acknowledgedAt': DateTime.now().millisecondsSinceEpoch,
//       'acknowledgedBy': user.name,
//     });
//   } catch (e, st) {
//     // ignore: avoid_print
//     print('ACKNOWLEDGE ERROR ==> $e');
//     // ignore: avoid_print
//     print(st);
//     rethrow;
//   }
// }

//   // ─── Auto-simulation (demo / testing) ───────────────────────────────────

//   void toggleAutoSimulation(bool on) {
//     _autoTimer?.cancel();
//     _autoTimer = null;
//     if (on) {
//       _autoTimer = Timer.periodic(const Duration(seconds: 18), (_) {
//         final templates = [
//           ('Fall Detected', 'Bathroom', AlertSeverity.critical, 'Possible fall — please check immediately'),
//           ('No Breathing Detected', 'Bedroom', AlertSeverity.critical, 'Immediate assistance required'),
//           ('Smoke Detected', 'Kitchen', AlertSeverity.critical, 'Possible fire hazard — check immediately'),
//           ('No Movement Detected', 'Living Room', AlertSeverity.warning, 'Please check on person'),
//           ('Room Temperature Abnormal', 'Bedroom', AlertSeverity.info, 'Environment outside comfortable range'),
//         ];
//         final t = templates[DateTime.now().second % templates.length];
//         raiseAlert(
//           severity: t.$3,
//           source: AlertSource.sensor,
//           title: t.$1,
//           room: t.$2,
//           note: t.$4,
//         );
//       });
//     }
//     state = state.copyWith(isAutoSimulating: on);
//   }
// }

// // ─── Providers ────────────────────────────────────────────────────────────────

// final alertProvider = NotifierProvider<AlertNotifier, AlertState>(
//   AlertNotifier.new,
// );

// /// Unread badge — only shown to guardians.
// final unreadCountProvider = Provider<int>((ref) {
//   final role = ref.watch(currentUserProvider)?.role;
//   if (role != UserRole.guardian) return 0;
//   return ref.watch(alertProvider).unreadCount;
// });
import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/alert_entry.dart';
import '../models/app_user.dart';
import 'auth_provider.dart';

// ─── State ────────────────────────────────────────────────────────────────────

class AlertState {
  final List<AlertEntry> alerts;
  final int unreadCount;
  final bool isAutoSimulating;

  const AlertState({
    this.alerts = const [],
    this.unreadCount = 0,
    this.isAutoSimulating = false,
  });

  AlertState copyWith({
    List<AlertEntry>? alerts,
    int? unreadCount,
    bool? isAutoSimulating,
  }) {
    return AlertState(
      alerts: alerts ?? this.alerts,
      unreadCount: unreadCount ?? this.unreadCount,
      isAutoSimulating: isAutoSimulating ?? this.isAutoSimulating,
    );
  }
}

// ─── Notifier ─────────────────────────────────────────────────────────────────

class AlertNotifier extends Notifier<AlertState> {
  Timer? _autoTimer;
  StreamSubscription<QuerySnapshot>? _firestoreSub;
  int _idCounter = 0;

  static final _db = FirebaseFirestore.instance;

  /// Returns the Firestore alerts collection for the given family doc id.
  static CollectionReference<Map<String, dynamic>> _alertsCol(String familyId) =>
      _db.collection('families').doc(familyId).collection('alerts');

  @override
  AlertState build() {
    ref.onDispose(() {
      _autoTimer?.cancel();
      _firestoreSub?.cancel();
    });

    // Watch auth state — when user changes, re-subscribe to their alerts.
    ref.listen(currentUserProvider, (_, user) {
      _subscribeToAlerts(user);
    });

    // Initial subscription
    _subscribeToAlerts(ref.read(currentUserProvider));

    return const AlertState();
  }

  String _nextId() =>
      'alert_${DateTime.now().millisecondsSinceEpoch}_${_idCounter++}';

  // ─── Firestore subscription ─────────────────────────────────────────────

  Future<void> _subscribeToAlerts(AppUser? user) async {
    _firestoreSub?.cancel();
    _firestoreSub = null;

    if (user == null) return;

    // Resolve this user's family doc id.
    final familyId = await _resolveFamilyId(user);
    if (familyId == null) return;

    _firestoreSub = _alertsCol(familyId)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .listen((snap) {
      final loaded = snap.docs
          .map((d) => AlertEntry.fromMap(d.data()))
          .toList();
      state = state.copyWith(alerts: loaded);
    }, onError: (e, st) {
      // ignore: avoid_print
      print('ALERTS SUBSCRIPTION ERROR ==> $e');
    });
  }

  /// Finds the family doc that contains this user's uid.
  Future<String?> _resolveFamilyId(AppUser user) async {
    try {
      final roleKey = user.role == UserRole.guardian ? 'guardian' : 'person';
      final snaps = await _db.collection('families').get();
      for (final doc in snaps.docs) {
        final roleMap = doc.data()[roleKey] as Map<String, dynamic>?;
        if (roleMap != null && roleMap['uid'] == user.uid) return doc.id;
      }
    } catch (_) {}
    return null;
  }

  // ─── Write alert (person raises, guardian sees) ─────────────────────────

  Future<void> raiseAlert({
    required AlertSeverity severity,
    required AlertSource source,
    required String title,
    String? room,
    required String note,
  }) async {
    final user = ref.read(currentUserProvider);
    final entry = AlertEntry(
      id: _nextId(),
      severity: severity,
      source: source,
      title: title,
      room: room,
      timestamp: DateTime.now(),
      note: note,
      senderId: user?.uid ?? '',
      senderName: user?.name ?? '',
    );

    // Optimistically update local state immediately.
    state = state.copyWith(
      alerts: [entry, ...state.alerts],
      unreadCount: state.unreadCount + 1,
    );

    // Persist to Firestore so guardian sees it in real time.
    if (user != null) {
      final familyId = await _resolveFamilyId(user);
      if (familyId != null) {
        await _alertsCol(familyId).doc(entry.id).set(entry.toMap());
      }
    }
  }

  // ─── Delete alert (swipe-to-delete) ─────────────────────────────────────

  Future<void> deleteAlert(String alertId) async {
    // Remove locally first for instant feedback.
    state = state.copyWith(
      alerts: state.alerts.where((a) => a.id != alertId).toList(),
    );

    final user = ref.read(currentUserProvider);
    if (user != null) {
      final familyId = await _resolveFamilyId(user);
      if (familyId != null) {
        await _alertsCol(familyId).doc(alertId).delete();
      }
    }
  }

  // ─── Mark read ───────────────────────────────────────────────────────────

  void markAllRead() {
    if (state.unreadCount == 0) return;
    state = state.copyWith(unreadCount: 0);
  }

  // ─── Send Acknowledged to person ─────────────────────────────────────────

Future<void> sendAcknowledged(String alertId) async {
  final user = ref.read(currentUserProvider);
  if (user == null) return;

  final familyId = await _resolveFamilyId(user);
  if (familyId == null) return;

  try {
    // Firestore mein acknowledged field update karo
    await _alertsCol(familyId).doc(alertId).update({
      'acknowledged': true,
      'acknowledgedAt': DateTime.now().millisecondsSinceEpoch,
      'acknowledgedBy': user.name,
    });
  } catch (e, st) {
    // ignore: avoid_print
    print('ACKNOWLEDGE ERROR ==> $e');
    // ignore: avoid_print
    print(st);
    rethrow;
  }
}

  // ─── Auto-simulation (demo / testing) ───────────────────────────────────

  void toggleAutoSimulation(bool on) {
    _autoTimer?.cancel();
    _autoTimer = null;
    if (on) {
      _autoTimer = Timer.periodic(const Duration(seconds: 18), (_) {
        final templates = [
          ('Fall Detected', 'Bathroom', AlertSeverity.critical, 'Possible fall — please check immediately'),
          ('No Breathing Detected', 'Bedroom', AlertSeverity.critical, 'Immediate assistance required'),
          ('Smoke Detected', 'Kitchen', AlertSeverity.critical, 'Possible fire hazard — check immediately'),
          ('No Movement Detected', 'Living Room', AlertSeverity.warning, 'Please check on person'),
          ('Room Temperature Abnormal', 'Bedroom', AlertSeverity.info, 'Environment outside comfortable range'),
        ];
        final t = templates[DateTime.now().second % templates.length];
        raiseAlert(
          severity: t.$3,
          source: AlertSource.sensor,
          title: t.$1,
          room: t.$2,
          note: t.$4,
        );
      });
    }
    state = state.copyWith(isAutoSimulating: on);
  }
}

// ─── Providers ────────────────────────────────────────────────────────────────

final alertProvider = NotifierProvider<AlertNotifier, AlertState>(
  AlertNotifier.new,
);

/// Unread badge — only shown to guardians.
final unreadCountProvider = Provider<int>((ref) {
  final role = ref.watch(currentUserProvider)?.role;
  if (role != UserRole.guardian) return 0;
  return ref.watch(alertProvider).unreadCount;
});
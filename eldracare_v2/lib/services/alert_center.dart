import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../models/alert_entry.dart';

class AlertCenter extends ChangeNotifier {
  AlertCenter._internal() {
    _seedDemoHistory();
  }

  static final AlertCenter instance = AlertCenter._internal();

  final List<AlertEntry> _alerts = [];
  int _unreadCount = 0;
  bool _autoSimulating = false;
  Timer? _autoTimer;
  int _idCounter = 0;

  List<AlertEntry> get alerts => List.unmodifiable(_alerts);
  int get unreadCount => _unreadCount;
  bool get isAutoSimulating => _autoSimulating;

  String _nextId() => 'alert_${DateTime.now().millisecondsSinceEpoch}_${_idCounter++}';

  void raiseAlert({
    required AlertSeverity severity,
    required AlertSource source,
    required String title,
    String? room,
    required String note,
  }) {
    final entry = AlertEntry(
      id: _nextId(),
      severity: severity,
      source: source,
      title: title,
      room: room,
      timestamp: DateTime.now(),
      note: note,
    );
    _alerts.insert(0, entry);
    _unreadCount++;
    notifyListeners();
  }

  void markAllRead() {
    if (_unreadCount == 0) return;
    _unreadCount = 0;
    notifyListeners();
  }

  void toggleAutoSimulation(bool on) {
    _autoSimulating = on;
    _autoTimer?.cancel();
    _autoTimer = null;
    if (on) {
      _autoTimer = Timer.periodic(const Duration(seconds: 18), (_) {
        final t = _randomSensorTemplate();
        raiseAlert(
          severity: t.severity,
          source: AlertSource.sensor,
          title: t.title,
          room: t.room,
          note: t.note,
        );
      });
    }
    notifyListeners();
  }

  _SensorTemplate _randomSensorTemplate() {
    final pool = <_SensorTemplate>[
      const _SensorTemplate(severity: AlertSeverity.critical, title: 'Fall Detected', room: 'Bathroom', note: 'Possible fall — please check immediately'),
      const _SensorTemplate(severity: AlertSeverity.critical, title: 'No Breathing Detected', room: 'Bedroom', note: 'Immediate assistance required'),
      const _SensorTemplate(severity: AlertSeverity.critical, title: 'Smoke Detected', room: 'Kitchen', note: 'Possible fire hazard — check immediately'),
      const _SensorTemplate(severity: AlertSeverity.warning, title: 'No Movement Detected', room: 'Living Room', note: 'Please check on person'),
      const _SensorTemplate(severity: AlertSeverity.warning, title: 'No Activity Detected', room: 'Living Room', note: 'Please check on person'),
      const _SensorTemplate(severity: AlertSeverity.info, title: 'Room Temperature Abnormal', room: 'Bedroom', note: 'Environment outside comfortable range'),
    ];
    return pool[Random().nextInt(pool.length)];
  }

  void _seedDemoHistory() {
    final now = DateTime.now();
    _alerts.addAll([
      AlertEntry(id: _nextId(), severity: AlertSeverity.warning, source: AlertSource.sensor, title: 'No Activity Detected', room: 'Living Room', timestamp: now.subtract(const Duration(hours: 3)), note: 'Please check on person'),
      AlertEntry(id: _nextId(), severity: AlertSeverity.warning, source: AlertSource.sensor, title: 'Fall Detected', room: 'Bathroom', timestamp: now.subtract(const Duration(hours: 9)), note: 'Resolved — person confirmed okay'),
      AlertEntry(id: _nextId(), severity: AlertSeverity.critical, source: AlertSource.sensor, title: 'No Breathing Detected', room: 'Bedroom', timestamp: now.subtract(const Duration(hours: 22)), note: 'Immediate assistance required'),
    ]);
  }

  @override
  void dispose() {
    _autoTimer?.cancel();
    super.dispose();
  }
}

class _SensorTemplate {
  final AlertSeverity severity;
  final String title;
  final String room;
  final String note;
  const _SensorTemplate({required this.severity, required this.title, required this.room, required this.note});
}

import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

enum AlertSeverity { critical, warning, info }

extension AlertSeverityStyle on AlertSeverity {
  Color get color {
    switch (this) {
      case AlertSeverity.critical: return AppColors.critical;
      case AlertSeverity.warning: return AppColors.warning;
      case AlertSeverity.info: return AppColors.infoBlue;
    }
  }

  Color get softColor {
    switch (this) {
      case AlertSeverity.critical: return AppColors.criticalSoft;
      case AlertSeverity.warning: return AppColors.warningSoft;
      case AlertSeverity.info: return AppColors.infoBlueSoft;
    }
  }

  String get badgeLabel {
    switch (this) {
      case AlertSeverity.critical: return 'Critical';
      case AlertSeverity.warning: return 'Warning';
      case AlertSeverity.info: return 'Info';
    }
  }

  IconData get icon {
    switch (this) {
      case AlertSeverity.critical: return Icons.warning_rounded;
      case AlertSeverity.warning: return Icons.access_time_filled_rounded;
      case AlertSeverity.info: return Icons.info_rounded;
    }
  }
}

enum AlertSource { panicButton, sensor, manualCheckIn }

extension AlertSourceLabel on AlertSource {
  String get label {
    switch (this) {
      case AlertSource.panicButton: return 'Panic Button';
      case AlertSource.sensor: return 'Sensor';
      case AlertSource.manualCheckIn: return 'Check-in';
    }
  }

  IconData get icon {
    switch (this) {
      case AlertSource.panicButton: return Icons.touch_app_rounded;
      case AlertSource.sensor: return Icons.sensors_rounded;
      case AlertSource.manualCheckIn: return Icons.fact_check_rounded;
    }
  }
}

class AlertEntry {
  final String id;
  final AlertSeverity severity;
  final AlertSource source;
  final String title;
  final String? room;
  final DateTime timestamp;
  final String note;
  final bool acknowledged;       
  final String? acknowledgedBy; 
  final String senderId;   // uid of the person who raised this alert
  final String senderName; // display name of that person, e.g. "Ali Khan"

  const AlertEntry({
    required this.id,
    required this.severity,
    required this.source,
    required this.title,
    this.room,
    required this.timestamp,
    required this.note,
    this.acknowledged = false,     
    this.acknowledgedBy,
    this.senderId = '',
    this.senderName = '',
  });

  String get timeAgo {
    final diff = DateTime.now().difference(timestamp);
    if (diff.inSeconds < 45) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'severity': severity.index,
    'source': source.index,
    'title': title,
    'room': room,
    'timestamp': timestamp.millisecondsSinceEpoch,
    'note': note,
    'acknowledged': acknowledged,
    'acknowledgedBy': acknowledgedBy,
    'senderId': senderId,
    'senderName': senderName,
  };

  factory AlertEntry.fromMap(Map<String, dynamic> m) => AlertEntry(
    id: m['id'] ?? '',
    severity: AlertSeverity.values[m['severity'] ?? 2],
    source: AlertSource.values[m['source'] ?? 1],
    title: m['title'] ?? '',
    room: m['room'],
    timestamp: DateTime.fromMillisecondsSinceEpoch(m['timestamp'] ?? 0),
    note: m['note'] ?? '',
    acknowledged: m['acknowledged'] ?? false,
    acknowledgedBy: m['acknowledgedBy'],
    senderId: m['senderId'] ?? '',
    senderName: m['senderName'] ?? '',
  );
}
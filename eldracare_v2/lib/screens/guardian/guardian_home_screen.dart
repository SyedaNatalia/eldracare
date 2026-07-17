// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/alert_entry.dart';
import '../../providers/alert_provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/eldra_bottom_nav.dart';
import 'guardian_alerts_screen.dart';
import 'guardian_dashboard_screen.dart';
import 'guardian_profile_screen.dart';

class GuardianHomeScreen extends ConsumerStatefulWidget {
  const GuardianHomeScreen({super.key});

  @override
  ConsumerState<GuardianHomeScreen> createState() => _GuardianHomeScreen();
}

class _GuardianHomeScreen extends ConsumerState<GuardianHomeScreen> {
  int _index = 0;
  int _knownAlertCount = 0;

  void _goTo(int i) => setState(() => _index = i);

  @override
  Widget build(BuildContext context) {
    final alertState = ref.watch(alertProvider);
    final user = ref.watch(currentUserProvider);

    // Show snackbar on new alert
    ref.listen<AlertState>(alertProvider, (previous, next) {
      if (previous == null) return;
      final isNewAlert = next.alerts.length > (previous.alerts.length);
      if (isNewAlert && next.alerts.isNotEmpty) {
        final latest = next.alerts.first;
        final isCritical = latest.severity == AlertSeverity.critical;
        isCritical
            ? HapticFeedback.heavyImpact()
            : HapticFeedback.mediumImpact();

        ScaffoldMessenger.of(context).clearSnackBars();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            backgroundColor: latest.severity.color,
            duration: const Duration(seconds: 5),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            content: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(latest.severity.icon, color: Colors.white, size: 18),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        latest.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        latest.room != null
                            ? '${user?.linkedPersonName ?? ''} • ${latest.room}'
                            : user?.linkedPersonName ?? '',
                        style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            action: SnackBarAction(
              label: 'VIEW',
              textColor: Colors.white,
              onPressed: () => setState(() => _index = 1),
            ),
          ),
        );
      }
    });

    final tabs = [
      GuardianDashboardScreen(onSeeAlerts: () => _goTo(1), onOpenProfile: () => _goTo(2)),
      GuardianAlertsScreen(onBack: () => _goTo(0)),
      GuardianProfileScreen(onSeeAlerts: () => _goTo(1), onBack: () => _goTo(0)),
    ];

    final unread = alertState.unreadCount;

    return Scaffold(
      extendBody: true,
      body: SafeArea(
        bottom: false,
        child: IndexedStack(index: _index, children: tabs),
      ),
      bottomNavigationBar: EldraBottomNav(
        currentIndex: _index,
        onTap: _goTo,
        badgeCounts: unread > 0 ? {1: unread} : const {},
      ),
    );
  }
}
// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../theme/app_colors.dart';
import '../../providers/alert_provider.dart';
import '../../providers/linked_persons_provider.dart';
import '../../widgets/alert_widgets.dart';
import '../../widgets/back_header_button.dart';

class GuardianAlertsScreen extends ConsumerStatefulWidget {
  final VoidCallback onBack;

  const GuardianAlertsScreen({super.key, required this.onBack});

  @override
  ConsumerState<GuardianAlertsScreen> createState() =>
      _GuardianAlertsScreenState();
}

class _GuardianAlertsScreenState extends ConsumerState<GuardianAlertsScreen> {
  @override
  void initState() {
    super.initState();
    ref.read(alertProvider.notifier).markAllRead();
  }

  // ─── Call 1122 ────────────────────────────────────────────────────────────

  Future<void> _callEmergency() async {
    final Uri callUri = Uri(scheme: 'tel', path: '1122');
    if (await canLaunchUrl(callUri)) {
      await launchUrl(callUri);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            behavior: SnackBarBehavior.floating,
            backgroundColor: Colors.red,
            content: Row(
              children: [
                Icon(Icons.error_rounded, color: Colors.white, size: 18),
                SizedBox(width: 8),
                Text('Could not launch dialer',
                    style: TextStyle(color: Colors.white)),
              ],
            ),
            duration: Duration(seconds: 2),
          ),
        );
      }
    }
  }

  // ─── Call whichever person raised this alert ──────────────────────────────

  Future<void> _callPerson(String phone) async {
    if (phone.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text('No phone number on file for this person.'),
          ),
        );
      }
      return;
    }
    final Uri callUri = Uri(scheme: 'tel', path: phone);
    if (await canLaunchUrl(callUri)) {
      await launchUrl(callUri, mode: LaunchMode.externalApplication);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            behavior: SnackBarBehavior.floating,
            backgroundColor: Colors.red,
            content: Text('Unable to start call.',
                style: TextStyle(color: Colors.white)),
          ),
        );
      }
    }
  }

  // ─── Send Acknowledged notification to person ─────────────────────────────

 Future<void> _sendAcknowledged(BuildContext context, String alertId) async {
  await ref.read(alertProvider.notifier).sendAcknowledged(alertId);
  if (!mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.safeGreen,
      content: Row(
        children: [
          Icon(Icons.check_circle_rounded, color: Colors.white, size: 18),
          SizedBox(width: 8),
          Text('Acknowledged sent to person',
              style: TextStyle(color: Colors.white)),
        ],
      ),
      duration: Duration(seconds: 2),
    ),
  );
}

  // ─── Build ────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final alerts = ref.watch(alertProvider).alerts;
    final linkedPersons = ref.watch(linkedPersonsProvider).value ?? [];
    // uid → phone, so we know who to call straight from the alert card.
    final phoneByUid = {for (final p in linkedPersons) p.uid: p.phone};

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
      children: [
        BackHeaderButton(onTap: widget.onBack),
        const SizedBox(height: 12),

        // ── Header ──────────────────────────────────────────────────────────
        const Row(children: [
          Icon(Icons.notifications_active_rounded,
              color: AppColors.primary, size: 22),
          SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Alert History',
                  style:
                      TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              Text('← Call 1122  •  Acknowledge →',
                  style: TextStyle(
                      fontSize: 11.5, color: AppColors.textSecondary)),
            ],
          ),
        ]),
        const SizedBox(height: 16),

        // ── Swipe hint card ─────────────────────────────────────────────────
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.primaryLight,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.primary.withOpacity(0.2)),
          ),
          child: Row(
            children: [
              // Left — Call 1122
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: AppColors.critical.withOpacity(0.12),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.call_rounded,
                          color: AppColors.critical, size: 16),
                    ),
                    const SizedBox(width: 6),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Swipe Left',
                            style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppColors.critical)),
                        Text('Call 1122',
                            style: TextStyle(
                                fontSize: 10,
                                color: AppColors.textSecondary)),
                      ],
                    ),
                  ],
                ),
              ),

              // Divider
              Container(
                  height: 32, width: 1, color: AppColors.border),

              // Right — Acknowledge
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: AppColors.safeGreen.withOpacity(0.12),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.check_circle_rounded,
                          color: AppColors.safeGreen, size: 16),
                    ),
                    const SizedBox(width: 6),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Swipe Right',
                            style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppColors.safeGreen)),
                        Text('Acknowledge',
                            style: TextStyle(
                                fontSize: 10,
                                color: AppColors.textSecondary)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // ── Empty state ──────────────────────────────────────────────────────
        if (alerts.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 40),
            child: Column(
              children: [
                Icon(Icons.check_circle_rounded,
                    color: AppColors.safeGreen, size: 52),
                SizedBox(height: 12),
                Text('All Quiet',
                    style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: AppColors.safeGreen)),
                SizedBox(height: 6),
                Text('No alerts yet',
                    style: TextStyle(color: AppColors.textSecondary)),
              ],
            ),
          )

        // ── Alert cards with swipe actions ───────────────────────────────────
        else
          ...alerts.asMap().entries.map((e) {
            final alert = e.value;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Dismissible(
                key: ValueKey(alert.id),
                direction: DismissDirection.horizontal,
                confirmDismiss: (direction) async {
  if (direction == DismissDirection.endToStart) {
    await _callEmergency();
  } else {
    await _sendAcknowledged(context, alert.id); 
  }
  return false;
},

                // Swipe RIGHT background (Acknowledge — green)
                background: Container(
                  alignment: Alignment.centerLeft,
                  padding: const EdgeInsets.only(left: 24),
                  decoration: BoxDecoration(
                    color: AppColors.safeGreen,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.check_circle_rounded,
                          color: Colors.white, size: 28),
                      SizedBox(height: 4),
                      Text('Acknowledge',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),

                // Swipe LEFT background (Call 1122 — red)
                secondaryBackground: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 24),
                  decoration: BoxDecoration(
                    color: AppColors.critical,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.call_rounded,
                          color: Colors.white, size: 28),
                      SizedBox(height: 4),
                      Text('Call 1122',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),

                child: AlertCard(
                  entry: alert,
                  isLatest: e.key == 0,
                  senderLabel: alert.senderName,
                  onCall: alert.senderId.isEmpty
                      ? null
                      : () => _callPerson(phoneByUid[alert.senderId] ?? ''),
                ),
              ),
            );
          }),
      ],
    );
  }
}
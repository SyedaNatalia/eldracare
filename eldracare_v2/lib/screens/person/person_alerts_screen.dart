// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/alert_entry.dart';
import '../../providers/alert_provider.dart';
import '../../theme/app_colors.dart';
import '../../widgets/alert_widgets.dart';
import '../../widgets/back_header_button.dart';

class PersonAlertsScreen extends ConsumerStatefulWidget {
  final VoidCallback onBack;

  const PersonAlertsScreen({super.key, required this.onBack});

  @override
  ConsumerState<PersonAlertsScreen> createState() => _PersonAlertsScreenState();
}

class _PersonAlertsScreenState extends ConsumerState<PersonAlertsScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulse;
  bool _isPressing = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))
      ..repeat(reverse: true);
    _pulse = Tween<double>(begin: 1.0, end: 1.08).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _raisePanic() {
    ref.read(alertProvider.notifier).raiseAlert(
      severity: AlertSeverity.critical,
      source: AlertSource.panicButton,
      title: 'Panic Button Pressed',
      note: 'Person manually requested help — respond immediately',
    );
    showDialog(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: const BoxDecoration(
                  color: AppColors.criticalSoft,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.notifications_active_rounded, color: AppColors.critical, size: 40),
              ),
              const SizedBox(height: 16),
              const Text('Alert Sent!', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
              const SizedBox(height: 8),
              const Text(
                'Your guardian has been notified immediately. Help is on the way.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13.5, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 22),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(46)),
                child: const Text('OK, Thank You'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _simulate(AlertSeverity severity, String title, String room, String note) {
    ref.read(alertProvider.notifier).raiseAlert(
      severity: severity,
      source: AlertSource.sensor,
      title: title,
      room: room,
      note: note,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: severity.color,
        content: Row(
          children: [
            Icon(severity.icon, color: Colors.white, size: 18),
            const SizedBox(width: 8),
            Text('"$title" sent to guardian', style: const TextStyle(color: Colors.white)),
          ],
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final alerts = ref.watch(alertProvider).alerts;
    return ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
          children: [
            BackHeaderButton(onTap: widget.onBack),
            const SizedBox(height: 12),
            // Header
            const Row(children: [
              Icon(Icons.notifications_active_rounded, color: AppColors.primary, size: 22),
              SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Alert Center', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                  Text('Live • Synced with guardian', style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary)),
                ],
              ),
            ]),
            const SizedBox(height: 24),

            // PANIC BUTTON
            Container(
              padding: const EdgeInsets.symmetric(vertical: 32),
              decoration: BoxDecoration(
                gradient: AppColors.cardGradient,
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(color: AppColors.primaryDark.withOpacity(0.25), blurRadius: 20, offset: const Offset(0, 8))
                ],
              ),
              child: Column(
                children: [
                  const Text('Emergency Help', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text('Tap to alert your guardian instantly', style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 12)),
                  const SizedBox(height: 28),
                  AnimatedBuilder(
                    animation: _pulse,
                    builder: (context, child) => Transform.scale(
                      scale: _isPressing ? 0.94 : _pulse.value,
                      child: child,
                    ),
                    child: GestureDetector(
                      onTapDown: (_) => setState(() => _isPressing = true),
                      onTapUp: (_) { setState(() => _isPressing = false); _raisePanic(); },
                      onTapCancel: () => setState(() => _isPressing = false),
                      child: Container(
                        width: 130,
                        height: 130,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.critical,
                          boxShadow: [
                            BoxShadow(color: AppColors.critical.withOpacity(0.5), blurRadius: 30, spreadRadius: 4),
                            BoxShadow(color: AppColors.critical.withOpacity(0.25), blurRadius: 60, spreadRadius: 10),
                          ],
                        ),
                        child: const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.warning_rounded, color: Colors.white, size: 36),
                            SizedBox(height: 4),
                            Text('PANIC', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 1.5)),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Demo sensor panel
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.primary.withOpacity(0.2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(children: [
                    Icon(Icons.science_rounded, size: 16, color: AppColors.primaryDark),
                    SizedBox(width: 6),
                    Text('Simulate Sensor Alert (Demo)', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.primaryDark)),
                  ]),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8, runSpacing: 8,
                    children: [
                      _simChip('🚨 Fall', AppColors.critical, () => _simulate(AlertSeverity.critical, 'Fall Detected', 'Bathroom', 'Possible fall — please check immediately')),
                      _simChip('🔥 Smoke', AppColors.critical, () => _simulate(AlertSeverity.critical, 'Smoke Detected', 'Kitchen', 'Possible fire hazard — check immediately')),
                      _simChip('⚠️ No Movement', AppColors.warning, () => _simulate(AlertSeverity.warning, 'No Movement Detected', 'Living Room', 'Please check on person')),
                      _simChip('💨 No Breathing', AppColors.critical, () => _simulate(AlertSeverity.critical, 'No Breathing Detected', 'Bedroom', 'Immediate assistance required')),
                    ],
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            ),
            const SizedBox(height: 24),

            const Text('Alert History', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
            const SizedBox(height: 10),
            if (alerts.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Text('No alerts yet.', style: TextStyle(color: AppColors.textSecondary)),
              )
            else
              ...alerts.asMap().entries.map((e) => AlertCard(entry: e.value, isLatest: e.key == 0)),
          ],
    );
  }

  Widget _panicFeature(IconData icon, String label) {
    return Column(
      children: [
        Icon(icon, color: Colors.white.withOpacity(0.7), size: 18),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 11)),
      ],
    );
  }

  Widget _simChip(String label, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(0.4)),
        ),
        child: Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color)),
      ),
    );
  }
}

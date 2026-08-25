// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../models/app_user.dart';
import '../../providers/alert_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/linked_persons_provider.dart';
import '../../theme/app_colors.dart';
import '../../widgets/alert_widgets.dart';

class GuardianDashboardScreen extends ConsumerWidget {
  final VoidCallback onSeeAlerts;
  final VoidCallback onOpenProfile;

  const GuardianDashboardScreen({
    super.key,
    required this.onSeeAlerts,
    required this.onOpenProfile,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final alertState = ref.watch(alertProvider);
    final user = ref.watch(currentUserProvider);
    final persons = ref.watch(linkedPersonsProvider).value ?? [];
    return _buildContent(context, alertState, user, persons);
  }

  Widget _buildContent(BuildContext context, AlertState alertState, dynamic user, List<AppUser> persons) {
    final recent = alertState.alerts.take(3).toList();
    final unread = alertState.unreadCount;
    final now = DateTime.now();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
      children: [
        // Header
        Row(
          children: [
            GestureDetector(
              onTap: onOpenProfile,
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [AppColors.primary, AppColors.primaryDark],
                  ),
                ),
                child: const CircleAvatar(
                  radius: 22,
                  backgroundColor: AppColors.primaryLight,
                  child: Icon(Icons.support_agent_rounded,
                      color: AppColors.primaryDark),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Good day,',
                      style: TextStyle(
                          fontSize: 12, color: AppColors.textSecondary)),
                  Text(user.name,
                      style: const TextStyle(
                          fontSize: 17, fontWeight: FontWeight.w700)),
                ],
              ),
            ),
            GestureDetector(
              onTap: onSeeAlerts,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.primary, AppColors.primaryDark],
                      ),
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withOpacity(0.3),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        )
                      ],
                    ),
                    child: const Icon(Icons.notifications_rounded,
                        color: Colors.white, size: 20),
                  ),
                  if (unread > 0)
                    Positioned(
                      right: -2,
                      top: -2,
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: const BoxDecoration(
                          color: AppColors.critical,
                          shape: BoxShape.circle,
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 16,
                          minHeight: 16,
                        ),
                        child: Text(
                          '$unread',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 20),

        // Status Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: AppColors.cardGradient,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryDark.withOpacity(0.3),
                blurRadius: 20,
                offset: const Offset(0, 8),
              )
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.circle,
                            color: AppColors.safeGreen, size: 8),
                        SizedBox(width: 5),
                        Text('Live Monitoring',
                            style: TextStyle(
                                color: Colors.white70, fontSize: 12)),
                      ],
                    ),
                  ),
                  Text(_timeStr(now),
                      style: const TextStyle(
                          color: Colors.white60, fontSize: 12)),
                ],
              ),

              const SizedBox(height: 14),

              Text(
                persons.isEmpty
                    ? 'No person linked yet'
                    : persons.length == 1
                        ? 'Person: ${persons.first.name}'
                        : 'Persons: ${persons.map((p) => p.name).join(', ')}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),

              const SizedBox(height: 14),

              Row(
                children: [
                  _statusChip(Icons.thermostat_rounded, 'Temp', '24°C'),
                  const SizedBox(width: 8),
                  _statusChip(Icons.directions_walk_rounded, 'Activity', 'Active'),
                  const SizedBox(width: 8),
                  _statusChip(Icons.air_rounded, 'Breathing', 'Normal'),
                ],
              ),

              const SizedBox(height: 16),

              Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => _showCallOptions(context, persons),
                  child: const Padding(
                    padding:
                        EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.call_rounded,
                            color: AppColors.primaryDark, size: 20),
                        SizedBox(width: 8),
                        Text(
                          'Call Person',
                          style: TextStyle(
                            color: AppColors.primaryDark,
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 22),

        // Alert summary
        Row(
          children: [
            Expanded(
              child: _SummaryCard(
                icon: Icons.warning_rounded,
                label: 'Critical',
                count: alertState.alerts
                    .where((a) => a.severity.index == 0)
                    .length,
                color: AppColors.critical,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _SummaryCard(
                icon: Icons.access_time_filled_rounded,
                label: 'Warnings',
                count: alertState.alerts
                    .where((a) => a.severity.index == 1)
                    .length,
                color: AppColors.warning,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _SummaryCard(
                icon: Icons.info_rounded,
                label: 'Info',
                count: alertState.alerts
                    .where((a) => a.severity.index == 2)
                    .length,
                color: AppColors.infoBlue,
              ),
            ),
          ],
        ),

        const SizedBox(height: 22),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Recent Alerts',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
            TextButton.icon(
              onPressed: onSeeAlerts,
              // icon: const Icon(Icons.arrow_forward_rounded, size: 14),
              label:
                  const Text('View all', style: TextStyle(fontSize: 12.5)),
            ),
          ],
        ),

        const SizedBox(height: 8),

        if (recent.isEmpty)
          _emptyState()
        else
          ...recent.map((a) =>
              RecentAlertPreviewRow(entry: a, onTap: onSeeAlerts)),
      ],
    );
  }

  void _showCallOptions(BuildContext context, List<AppUser> persons) {
  if (persons.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('No phone number on file for the person yet.')),
    );
    return;
  }

  // Multiple linked persons — let the guardian pick who to call first.
  if (persons.length > 1) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40, height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(height: 20),
              const Text('Who do you want to call?',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              ...persons.map((p) => ListTile(
                    leading: const CircleAvatar(child: Icon(Icons.person_rounded)),
                    title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(p.phone.isEmpty ? 'No phone on file' : p.phone),
                    onTap: () {
                      Navigator.pop(context);
                      _showSinglePersonCallSheet(context, p.name, p.phone);
                    },
                  )),
            ],
          ),
        ),
      ),
    );
    return;
  }

  // Only one linked person — go straight to the call sheet.
  final person = persons.first;
  _showSinglePersonCallSheet(context, person.name, person.phone);
}

void _showSinglePersonCallSheet(BuildContext context, String name, String phone) {
  if (phone.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('No phone number on file for $name yet.')),
    );
    return;
  }

  showModalBottomSheet(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40, height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(height: 20),
            Text('Call $name',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 20),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.call_rounded,
                    color: AppColors.primaryDark, size: 24),
              ),
              title: const Text('Phone Call',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text(phone,
                  style: const TextStyle(
                      fontSize: 12, color: AppColors.textSecondary)),
              onTap: () {
                Navigator.pop(context);
                _makeCall(context, phone);
              },
            ),
            const Divider(),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5E9),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Image.asset(
                  'assets/icons/whatsapp.jpg',
                  width: 24,
                  height: 24,
                ),
              ),
              title: const Text('WhatsApp Call',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text(phone,
                  style: const TextStyle(
                      fontSize: 12, color: AppColors.textSecondary)),
              onTap: () {
                Navigator.pop(context);
                _makeWhatsAppCall(context, phone);
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    ),
  );
}

Future<void> _makeCall(BuildContext context, String phone) async {
  final uri = Uri(scheme: 'tel', path: phone);
  if (await canLaunchUrl(uri)) {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  } else {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to start call.')),
      );
    }
  }
}

Future<void> _makeWhatsAppCall(BuildContext context, String phone) async {
  final cleaned = phone.replaceAll(RegExp(r'[^\d]'), '');
  final uri = Uri.parse('https://api.whatsapp.com/send?phone=$cleaned');
  if (await canLaunchUrl(uri)) {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  } else {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('WhatsApp not installed on this device.')),
      );
    }
  }
}

  String _timeStr(DateTime dt) {
    final h = dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour);
    final m = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    return '$h:$m $period';
  }

  Widget _statusChip(IconData icon, String label, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.12),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Colors.white70, size: 13),
                const SizedBox(width: 3),
                Text(label,
                    style: const TextStyle(
                        color: Colors.white60, fontSize: 10)),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _emptyState() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.safeGreenSoft,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.safeGreen.withOpacity(0.2)),
      ),
      child: const Row(
        children: [
          Icon(Icons.check_circle_rounded,
              color: AppColors.safeGreen, size: 28),
          SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('All Clear',
                  style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.safeGreen)),
              Text('Person is safe — no alerts',
                  style: TextStyle(
                      fontSize: 12, color: AppColors.textSecondary)),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final int count;
  final Color color;

  const _SummaryCard({
    required this.icon,
    required this.label,
    required this.count,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.06),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 6),
          Text(
            '$count',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          Text(label,
              style: const TextStyle(
                  fontSize: 11, color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}
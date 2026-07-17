// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../providers/alert_provider.dart';
import '../../providers/auth_provider.dart';
import '../../theme/app_colors.dart';
import '../../widgets/alert_widgets.dart';

class PersonDashboardScreen extends ConsumerWidget {
  final VoidCallback onSeeAlerts;
  final VoidCallback onOpenProfile;

  const PersonDashboardScreen({super.key, required this.onSeeAlerts, required this.onOpenProfile});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final alertState = ref.watch(alertProvider);
    final user = ref.watch(currentUserProvider);
    return _buildContent(context, alertState, user);
  }

  Widget _buildContent(BuildContext context, AlertState alertState, dynamic user) {
    final recent = alertState.alerts.take(3).toList();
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
                  gradient: LinearGradient(colors: [AppColors.primary, AppColors.primaryDark]),
                ),
                child: const CircleAvatar(
                  radius: 22,
                  backgroundColor: AppColors.primaryLight,
                  child: Icon(Icons.person, color: AppColors.primaryDark),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Good day,', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                  Text(user.name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                ],
              ),
            ),
            GestureDetector(
              onTap: onSeeAlerts,
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [AppColors.primary, AppColors.primaryDark]),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 4))],
                ),
                child: const Icon(Icons.notifications_rounded, color: Colors.white, size: 20),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),

        // Status card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: AppColors.cardGradient,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [BoxShadow(color: AppColors.primaryDark.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 8))],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.circle, color: AppColors.safeGreen, size: 8),
                        const SizedBox(width: 5),
                        Text(
                          '${now.day} ${_monthName(now.month)} ${now.year}',
                          style: const TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  Text(_timeStr(now), style: const TextStyle(color: Colors.white70, fontSize: 12)),
                ],
              ),
              const SizedBox(height: 14),
              const Text('Current Status', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 14),
              Row(
                children: [
                  _statusChip(Icons.timer_rounded, 'Last Active', '12:00 PM'),
                  const SizedBox(width: 10),
                  _statusChip(Icons.sensors_rounded, 'Sensors', 'Live'),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.support_agent_rounded, color: Colors.white70, size: 16),
                    const SizedBox(width: 8),
                    Text('Guardian: ${user.linkedPersonName}',
                        style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.safeGreen,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Text('Linked', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  // onTap: () => _callGuardian(context, user),
                  onTap: () => _showCallOptions(context, user),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.call_rounded, color: AppColors.primaryDark, size: 20),
                        SizedBox(width: 8),
                        Text(
                          'Call Guardian',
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

        // Quick zones
        const Text('Home Zones', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
        const SizedBox(height: 10),
        const _HomeZonesRow(
          zones: [
            _ZoneData('Bedroom', Icons.bed_rounded, true),
            _ZoneData('Kitchen', Icons.kitchen_rounded, true),
            _ZoneData('Living Room', Icons.weekend_rounded, true),
            _ZoneData('Bathroom', Icons.bathtub_rounded, false),
          ],
        ),
        const SizedBox(height: 22),

        // Recent alerts
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Recent Alerts', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
            TextButton.icon(
              onPressed: onSeeAlerts,
              // icon: const Icon(Icons.arrow_forward_rounded, size: 14),
              label: const Text('View all', style: TextStyle(fontSize: 12.5)),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (recent.isEmpty)
          _emptyAlerts()
        else
          ...recent.map((a) => RecentAlertPreviewRow(entry: a, onTap: onSeeAlerts)),
      ],
    );
  }

  void _showCallOptions(BuildContext context, dynamic user) {
  final phone = user?.linkedPersonPhone ?? '';

  if (phone.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('No phone number on file for the guardian yet.')),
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
            const Text('Call Guardian',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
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
            Row(children: [
              Icon(icon, color: Colors.white70, size: 14),
              const SizedBox(width: 4),
              Text(label, style: const TextStyle(color: Colors.white60, fontSize: 11)),
            ]),
            const SizedBox(height: 4),
            Text(value, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }

  Widget _emptyAlerts() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.safeGreenSoft,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.safeGreen.withOpacity(0.2)),
      ),
      child: const Column(
        children: [
          Icon(Icons.check_circle_rounded, color: AppColors.safeGreen, size: 36),
          SizedBox(height: 8),
          Text('All Clear!', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: AppColors.safeGreen)),
          SizedBox(height: 4),
          Text('No alerts at the moment', style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary)),
        ],
      ),
    );
  }

  String _monthName(int m) {
    const months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    return months[m - 1];
  }

  String _timeStr(DateTime dt) {
    final h = dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour);
    final m = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    return '$h:$m $period';
  }
}

class _ZoneData {
  final String name;
  final IconData icon;
  final bool safe;
  const _ZoneData(this.name, this.icon, this.safe);
}

class _HomeZonesRow extends StatefulWidget {
  final List<_ZoneData> zones;

  const _HomeZonesRow({required this.zones});

  @override
  State<_HomeZonesRow> createState() => _HomeZonesRowState();
}

class _HomeZonesRowState extends State<_HomeZonesRow> {
  String? _selected;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (int i = 0; i < widget.zones.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          _zoneCard(widget.zones[i]),
        ],
      ],
    );
  }

  Widget _zoneCard(_ZoneData zone) {
    final isSelected = _selected == zone.name;
    final baseColor = zone.safe ? AppColors.safeGreen : AppColors.critical;
    final baseSoft = zone.safe ? AppColors.safeGreenSoft : AppColors.criticalSoft;

    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => setState(() => _selected = isSelected ? null : zone.name),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
            decoration: BoxDecoration(
              color: isSelected ? baseColor.withOpacity(0.22) : baseSoft,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: isSelected ? baseColor : baseColor.withOpacity(0.3), width: isSelected ? 1.6 : 1),
            ),
            child: Column(
              children: [
                Icon(zone.icon, size: 20, color: baseColor),
                const SizedBox(height: 4),
                Text(zone.name, style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w600, color: baseColor), textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
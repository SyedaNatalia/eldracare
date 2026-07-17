import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/auth_provider.dart';
import '../../routes/app_routes.dart';
import '../../theme/app_colors.dart';
import '../../widgets/back_header_button.dart';
import '../../widgets/confirm_sign_out_dialog.dart';

class PersonProfileScreen extends ConsumerWidget {
  final VoidCallback onSeeAlerts;
  final VoidCallback onBack;

  const PersonProfileScreen({super.key, required this.onSeeAlerts, required this.onBack});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
      children: [
        BackHeaderButton(onTap: onBack),
        const SizedBox(height: 12),
        // Profile card
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: AppColors.cardGradient,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(3),
                decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.white24),
                child: const CircleAvatar(
                  radius: 40,
                  backgroundColor: Colors.white30,
                  child: Icon(Icons.elderly_rounded, size: 46, color: Colors.white),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                user?.name ?? '',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Person · ID: ${user?.id ?? ''}',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        _SectionCard(
          title: 'Personal Information',
          icon: Icons.person_outline_rounded,
          children: [
            _InfoRow(Icons.cake_rounded, 'Age', '${user?.age ?? ''} years'),
            _InfoRow(Icons.phone_rounded, 'Phone', user?.phone ?? ''),
            _InfoRow(Icons.emergency_rounded, 'Emergency', user?.emergencyContact ?? ''),
            _InfoRow(Icons.home_rounded, 'Address', user?.address ?? ''),
          ],
        ),
        const SizedBox(height: 14),
        _SectionCard(
          title: 'Care Network',
          icon: Icons.people_rounded,
          children: [
            _InfoRow(Icons.support_agent_rounded, 'Guardian', user?.linkedPersonName ?? ''),
          ],
        ),
        const SizedBox(height: 14),
        _SectionCard(
          title: 'Quick Actions',
          icon: Icons.flash_on_rounded,
          children: [
            _ActionRow(
              icon: Icons.notifications_active_rounded,
              label: 'View Alert History',
              color: AppColors.critical,
              onTap: onSeeAlerts,
            ),
          ],
        ),
        const SizedBox(height: 24),

        OutlinedButton.icon(
          onPressed: () async {
            final confirmed = await confirmSignOut(context);
            if (!confirmed || !context.mounted) return;
            ref.read(authProvider.notifier).logout();
            Navigator.pushNamedAndRemoveUntil(
              context, AppRoutes.welcome, (r) => false,
            );
          },
          icon: const Icon(Icons.logout_rounded),
          label: const Text('Sign Out'),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.critical,
            side: const BorderSide(color: AppColors.critical),
            minimumSize: const Size.fromHeight(50),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
      ],
    );
  }
}

// ─── Private Widgets (plain StatelessWidget — no ref needed) ──────────────────

class _SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;

  const _SectionCard({required this.title, required this.icon, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(icon, color: AppColors.primary, size: 16),
            const SizedBox(width: 6),
            Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textSecondary)),
          ]),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow(this.icon, this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppColors.textSecondary),
          const SizedBox(width: 10),
          Text('$label:', style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionRow({required this.icon, required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 10),
            Expanded(
              child: Text(label, style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: color)),
            ),
            Icon(Icons.chevron_right_rounded, size: 18, color: color),
          ],
        ),
      ),
    );
  }
}

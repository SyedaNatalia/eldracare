// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import '../models/alert_entry.dart';
import '../theme/app_colors.dart';

class AlertCard extends StatelessWidget {
  final AlertEntry entry;
  final bool isLatest;
  /// Shown when a guardian has multiple linked persons — makes it clear
  /// who this alert is from. Pass null to hide (e.g. on person's own screen).
  final String? senderLabel;
  /// If provided, shows a call button that invokes this when tapped.
  final VoidCallback? onCall;

  const AlertCard({
    super.key,
    required this.entry,
    this.isLatest = false,
    this.senderLabel,
    this.onCall,
  });

  @override
  Widget build(BuildContext context) {
    final s = entry.severity;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: s.softColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isLatest ? s.color : s.color.withOpacity(0.2),
          width: isLatest ? 1.8 : 1,
        ),
        boxShadow: isLatest
            ? [BoxShadow(color: s.color.withOpacity(0.12), blurRadius: 12, offset: const Offset(0, 4))]
            : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: s.color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(s.icon, color: s.color, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        entry.title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14.5,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    if (isLatest)
                      Container(
                        margin: const EdgeInsets.only(right: 6),
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                        decoration: BoxDecoration(
                          color: s.color,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text('NEW',
                            style: TextStyle(color: Colors.white, fontSize: 9.5, fontWeight: FontWeight.w700)),
                      ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                      decoration: BoxDecoration(
                        color: s.color,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        s.badgeLabel,
                        style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
                if (senderLabel != null && senderLabel!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 2, bottom: 2),
                    child: Row(
                      children: [
                        Icon(Icons.person_rounded, size: 13, color: s.color),
                        const SizedBox(width: 4),
                        Text('From: $senderLabel',
                            style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: s.color)),
                        if (onCall != null) ...[
                          const SizedBox(width: 8),
                          InkWell(
                            onTap: onCall,
                            borderRadius: BorderRadius.circular(20),
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: s.color.withOpacity(0.15),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(Icons.call_rounded, size: 13, color: s.color),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 12,
                  runSpacing: 4,
                  children: [
                    if (entry.room != null)
                      _chip(Icons.location_on_rounded, entry.room!),
                    _chip(Icons.access_time_rounded, entry.timeAgo),
                    _chip(entry.source.icon, entry.source.label),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  entry.note,
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: s.color),
                ),
                // Acknowledged badge
if (entry.acknowledged)
  Padding(
    padding: const EdgeInsets.only(top: 6),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.safeGreen.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.safeGreen.withOpacity(0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.check_circle_rounded,
              color: AppColors.safeGreen, size: 13),
          const SizedBox(width: 5),
          Text(
            entry.acknowledgedBy != null
                ? 'Acknowledged by ${entry.acknowledgedBy}'
                : 'Acknowledged',
            style: const TextStyle(
                fontSize: 11,
                color: AppColors.safeGreen,
                fontWeight: FontWeight.w600),
          ),
        ],
      ),
    ),
  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(IconData icon, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: AppColors.textSecondary),
        const SizedBox(width: 3),
        Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
      ],
    );
  }
}

class RecentAlertPreviewRow extends StatelessWidget {
  final AlertEntry entry;
  final VoidCallback? onTap;

  const RecentAlertPreviewRow({super.key, required this.entry, this.onTap});

  @override
  Widget build(BuildContext context) {
    final s = entry.severity;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: s.softColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: s.color.withOpacity(0.2)),
        ),
        child: Row(
          children: [
            Icon(s.icon, color: s.color, size: 18),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(entry.title, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
                  if (entry.room != null)
                    Text(entry.room!, style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary)),
                ],
              ),
            ),
            Text(entry.timeAgo, style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary)),
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right_rounded, size: 16, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }
}
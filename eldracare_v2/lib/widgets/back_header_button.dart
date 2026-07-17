import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Small circular back-arrow button used at the top of tab screens
/// (Alerts, Profile) to return to the Home tab.
class BackHeaderButton extends StatelessWidget {
  final VoidCallback onTap;

  const BackHeaderButton({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: const BoxDecoration(
            color: AppColors.primaryLight,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 16,
            color: AppColors.primary,
          ),
        ),
      ),
    );
  }
}

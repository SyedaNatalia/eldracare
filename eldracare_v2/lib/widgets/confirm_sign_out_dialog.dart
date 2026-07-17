import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Shows a confirm dialog before signing out. Returns true if the user
/// confirmed, false/null otherwise.
Future<bool> confirmSignOut(BuildContext context) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Row(
        children: [
          Icon(Icons.logout_rounded, color: AppColors.critical),
          SizedBox(width: 10),
          Text('Sign Out?'),
        ],
      ),
      content: const Text('Are you sure you want to sign out of your account?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(ctx, true),
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.critical),
          child: const Text('Sign Out'),
        ),
      ],
    ),
  );
  return result ?? false;
}

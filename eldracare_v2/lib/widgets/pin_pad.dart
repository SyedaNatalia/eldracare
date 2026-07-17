// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Reusable 4-digit PIN entry with animated dots and numeric keypad.
class PinPad extends StatelessWidget {
  final String pin;
  final int maxLength;
  final void Function(String digit) onDigit;
  final VoidCallback onDelete;

  const PinPad({
    super.key,
    required this.pin,
    this.maxLength = 4,
    required this.onDigit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Dots
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(maxLength, (i) {
            final filled = i < pin.length;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.symmetric(horizontal: 10),
              width: filled ? 20 : 18,
              height: filled ? 20 : 18,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: filled ? AppColors.pinFilled : Colors.transparent,
                border: Border.all(
                  color: filled ? AppColors.pinFilled : AppColors.pinEmpty,
                  width: 2,
                ),
                boxShadow: filled
                    ? [BoxShadow(color: AppColors.pinFilled.withOpacity(0.35), blurRadius: 8, spreadRadius: 1)]
                    : null,
              ),
            );
          }),
        ),
        const SizedBox(height: 36),
        // Keypad
        Column(
          children: [
            _row(['1', '2', '3']),
            const SizedBox(height: 14),
            _row(['4', '5', '6']),
            const SizedBox(height: 14),
            _row(['7', '8', '9']),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(width: 80),
                const SizedBox(width: 16),
                _digitButton('0'),
                const SizedBox(width: 16),
                _deleteButton(),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Widget _row(List<String> digits) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: digits.map((d) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: _digitButton(d),
        );
      }).toList(),
    );
  }

  Widget _digitButton(String digit) {
    return _PinButton(
      onTap: pin.length < maxLength ? () => onDigit(digit) : null,
      child: Text(
        digit,
        style: const TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }

  Widget _deleteButton() {
    return _PinButton(
      onTap: pin.isNotEmpty ? onDelete : null,
      child: const Icon(Icons.backspace_outlined, size: 22, color: AppColors.textPrimary),
    );
  }
}

class _PinButton extends StatelessWidget {
  final VoidCallback? onTap;
  final Widget child;

  const _PinButton({required this.onTap, required this.child});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        splashColor: AppColors.primaryLight,
        child: Container(
          width: 76,
          height: 76,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.border),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: child,
        ),
      ),
    );
  }
}

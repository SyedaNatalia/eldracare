// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/app_user.dart';
import '../../providers/auth_provider.dart';
import '../../providers/linked_persons_provider.dart';
import '../../routes/app_routes.dart';
import '../../theme/app_colors.dart';
import '../../widgets/back_header_button.dart';
import '../../widgets/confirm_sign_out_dialog.dart';
import '../../widgets/pin_pad.dart';

class GuardianProfileScreen extends ConsumerStatefulWidget {
  final VoidCallback onSeeAlerts;
  final VoidCallback onBack;

  const GuardianProfileScreen({super.key, required this.onSeeAlerts, required this.onBack});

  @override
  ConsumerState<GuardianProfileScreen> createState() => _GuardianProfileScreenState();
}

class _GuardianProfileScreenState extends ConsumerState<GuardianProfileScreen> {
  // Which linked person is currently selected in the "Person Under Care"
  // dropdown — supports a guardian having many linked persons.
  String? _selectedPersonId;

  void _showChangePinDialog(BuildContext context, String personId, String personName) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ChangePinSheet(personId: personId, personName: personName),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final personsAsync = ref.watch(linkedPersonsProvider);
    final persons = personsAsync.value ?? const <AppUser>[];

    // Keep selection valid as the live list changes (new person pairs, etc).
    AppUser? selected;
    if (persons.isNotEmpty) {
      selected = persons.firstWhere(
        (p) => p.id == _selectedPersonId,
        orElse: () => persons.first,
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
      children: [
        BackHeaderButton(onTap: widget.onBack),
        const SizedBox(height: 12),

        // ── Profile card ──────────────────────────────────────────────────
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
                  child: Icon(Icons.support_agent_rounded, size: 46, color: Colors.white),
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
                  'Guardian · ID: ${user?.id ?? ''}',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // ── Pairing code card ─────────────────────────────────────────────
        _PairingCodeCard(code: user?.pairingCode ?? ''),
        const SizedBox(height: 14),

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

        // ── Person Under Care — dropdown, supports many linked persons ─────
        _SectionCard(
          title: 'People Under Care (${persons.length})',
          icon: Icons.elderly_rounded,
          children: [
            if (persons.isEmpty)
              const _InfoRow(Icons.person_rounded, 'Person', 'Not linked yet')
            else ...[
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: DropdownButtonFormField<String>(
                  value: selected?.id,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: 'Select person',
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  items: persons
                      .map((p) => DropdownMenuItem(value: p.id, child: Text(p.name)))
                      .toList(),
                  onChanged: (v) => setState(() => _selectedPersonId = v),
                ),
              ),
              if (selected != null) ...[
                _InfoRow(Icons.cake_rounded, 'Age', '${selected.age} years'),
                _InfoRow(Icons.phone_rounded, 'Phone', selected.phone),
                _InfoRow(Icons.emergency_rounded, 'Emergency', selected.emergencyContact),
                _InfoRow(Icons.home_rounded, 'Address', selected.address),
              ],
            ],
          ],
        ),
        const SizedBox(height: 14),

        // ── Guardian controls ─────────────────────────────────────────────
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.primaryLight,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.primary.withOpacity(0.3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(children: [
                Icon(Icons.admin_panel_settings_rounded, color: AppColors.primary, size: 16),
                SizedBox(width: 6),
                Text('Guardian Controls', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.primaryDark)),
              ]),
              const SizedBox(height: 14),
              _ControlTile(
                icon: Icons.pin_rounded,
                label: 'Change Person PIN',
                subtitle: selected != null
                    ? "Update the 4-digit PIN for ${selected.name}"
                    : 'Link a person first to change their PIN',
                color: AppColors.primary,
                onTap: selected == null
                    ? null
                    : () => _showChangePinDialog(context, selected!.id, selected.name),
              ),
              const SizedBox(height: 10),
              _ControlTile(
                icon: Icons.notifications_active_rounded,
                label: 'View Alert History',
                subtitle: 'See all alerts from linked persons',
                color: AppColors.warning,
                onTap: widget.onSeeAlerts,
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        OutlinedButton.icon(
          onPressed: () async {
            final confirmed = await confirmSignOut(context);
            if (!confirmed || !context.mounted) return;
            ref.read(authProvider.notifier).logout();
            Navigator.pushNamedAndRemoveUntil(context, AppRoutes.welcome, (r) => false);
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

// ─── Pairing Code Card ────────────────────────────────────────────────────────

class _PairingCodeCard extends ConsumerStatefulWidget {
  final String code;
  const _PairingCodeCard({required this.code});

  @override
  ConsumerState<_PairingCodeCard> createState() => _PairingCodeCardState();
}

class _PairingCodeCardState extends ConsumerState<_PairingCodeCard> {
  bool _copied = false;

  Future<void> _copyCode() async {
    if (widget.code.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: widget.code));
    setState(() => _copied = true);
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final code = widget.code.isNotEmpty ? widget.code : '——————';

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primaryDark, AppColors.primary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: AppColors.primary.withOpacity(0.25), blurRadius: 16, offset: const Offset(0, 6)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(children: [
            Icon(Icons.link_rounded, color: Colors.white70, size: 16),
            SizedBox(width: 6),
            Text('MY PAIRING CODE', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white70, letterSpacing: 1.2)),
          ]),
          const SizedBox(height: 4),
          const Text(
            'Share this code with the person you care for so they can link to your account during sign-up. The same code can be reused to link more than one person.',
            style: TextStyle(fontSize: 11.5, color: Colors.white60),
          ),
          const SizedBox(height: 16),

          // Code display
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.12),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white30),
            ),
            child: Text(
              code,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                letterSpacing: 4,
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Copy button (full width — no regenerate)
          GestureDetector(
            onTap: _copyCode,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: _copied ? Colors.white : Colors.white.withOpacity(0.18),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    _copied ? Icons.check_rounded : Icons.copy_rounded,
                    size: 16,
                    color: _copied ? AppColors.primary : Colors.white,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    _copied ? 'Copied!' : 'Copy Code',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: _copied ? AppColors.primary : Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Change PIN Sheet ─────────────────────────────────────────────────────────

class _ChangePinSheet extends ConsumerStatefulWidget {
  final String personId;
  final String personName;
  const _ChangePinSheet({required this.personId, required this.personName});

  @override
  ConsumerState<_ChangePinSheet> createState() => _ChangePinSheetState();
}

class _ChangePinSheetState extends ConsumerState<_ChangePinSheet> {
  String _newPin = '';
  String _confirmPin = '';
  bool _confirming = false;
  bool _success = false;

  void _onDigit(String d) {
    if (!_confirming && _newPin.length < 4) {
      setState(() => _newPin += d);
      if (_newPin.length == 4) {
        Future.delayed(const Duration(milliseconds: 200), () {
          if (mounted) setState(() => _confirming = true);
        });
      }
    } else if (_confirming && _confirmPin.length < 4) {
      setState(() => _confirmPin += d);
      if (_confirmPin.length == 4) {
        Future.delayed(const Duration(milliseconds: 200), () => _save());
      }
    }
  }

  void _onDelete() {
    setState(() {
      if (_confirming) {
        if (_confirmPin.isNotEmpty) {
          _confirmPin = _confirmPin.substring(0, _confirmPin.length - 1);
        } else {
          _confirming = false;
          _newPin = '';
        }
      } else {
        if (_newPin.isNotEmpty) _newPin = _newPin.substring(0, _newPin.length - 1);
      }
    });
  }

  void _save() {
    if (_newPin != _confirmPin) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text("PINs don't match. Try again."),
        backgroundColor: AppColors.critical,
      ));
      setState(() { _newPin = ''; _confirmPin = ''; _confirming = false; });
      return;
    }
    ref.read(authProvider.notifier).changePersonPin(widget.personId, _newPin);
    setState(() => _success = true);
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) Navigator.pop(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    final personName = widget.personName;
    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      maxChildSize: 0.92,
      minChildSize: 0.5,
      builder: (_, scrollCtrl) => Container(
        decoration: const BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40, height: 4,
              decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(10)),
            ),
            Expanded(
              child: SingleChildScrollView(
                controller: scrollCtrl,
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 30),
                child: _success
                    ? Column(children: [
                        const SizedBox(height: 40),
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: const BoxDecoration(color: AppColors.safeGreenSoft, shape: BoxShape.circle),
                          child: const Icon(Icons.check_circle_rounded, color: AppColors.safeGreen, size: 52),
                        ),
                        const SizedBox(height: 16),
                        const Text("PIN Updated!", style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.safeGreen)),
                        const SizedBox(height: 8),
                        Text("$personName's PIN has been changed.", style: const TextStyle(color: AppColors.textSecondary)),
                      ])
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(12)),
                              child: const Icon(Icons.pin_rounded, color: AppColors.primary, size: 20),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Change Person PIN', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                                  Text(
                                    _confirming
                                        ? 'Confirm the new PIN for $personName'
                                        : 'Set a new 4-digit PIN for $personName',
                                    style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
                                  ),
                                ],
                              ),
                            ),
                          ]),
                          const SizedBox(height: 32),
                          Center(child: PinPad(pin: _confirming ? _confirmPin : _newPin, onDigit: _onDigit, onDelete: _onDelete)),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Private Widgets ──────────────────────────────────────────────────────────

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
            child: Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );
  }
}

class _ControlTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final Color color;
  final VoidCallback? onTap;

  const _ControlTile({required this.icon, required this.label, required this.subtitle, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final disabled = onTap == null;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Opacity(
          opacity: disabled ? 0.5 : 1,
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(10)),
                  child: Icon(icon, color: color, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: color)),
                      Text(subtitle, style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary)),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: color),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
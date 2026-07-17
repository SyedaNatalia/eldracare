// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import '../../models/app_user.dart';
import '../../providers/auth_provider.dart';
import '../../routes/app_routes.dart';
import '../../theme/app_colors.dart';
import '../../widgets/pin_pad.dart';

class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key});

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  int _step = 0; // 0 = role, 1 = details, 2 = pin
  UserRole _role = UserRole.person;
  String _pin = '';
  String _confirmPin = '';
  bool _confirmingPin = false;

  final _nameCtrl = TextEditingController();
  final _ageCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emergencyCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _pairingCtrl = TextEditingController(); // only used for person role
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _ageCtrl.dispose();
    _phoneCtrl.dispose();
    _emergencyCtrl.dispose();
    _addressCtrl.dispose();
    _pairingCtrl.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_step == 1) {
      if (!_formKey.currentState!.validate()) return;
    }
    setState(() => _step++);
  }

  void _onDigit(String d) {
    if (!_confirmingPin && _pin.length < 4) {
      setState(() => _pin += d);
      if (_pin.length == 4) {
        Future.delayed(const Duration(milliseconds: 200), () {
          if (mounted) setState(() => _confirmingPin = true);
        });
      }
    } else if (_confirmingPin && _confirmPin.length < 4) {
      setState(() => _confirmPin += d);
      if (_confirmPin.length == 4) {
        Future.delayed(const Duration(milliseconds: 200), () => _completeSignup());
      }
    }
  }

  void _onDelete() {
    setState(() {
      if (_confirmingPin) {
        if (_confirmPin.isNotEmpty) {
          _confirmPin = _confirmPin.substring(0, _confirmPin.length - 1);
        } else {
          _confirmingPin = false;
          _pin = '';
        }
      } else {
        if (_pin.isNotEmpty) _pin = _pin.substring(0, _pin.length - 1);
      }
    });
  }

  Future<void> _completeSignup() async {
    if (_pin != _confirmPin) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('PINs do not match. Please try again.'),
        backgroundColor: AppColors.critical,
        behavior: SnackBarBehavior.floating,
      ));
      setState(() { _pin = ''; _confirmPin = ''; _confirmingPin = false; });
      return;
    }

    final name = _nameCtrl.text.trim();
    final age = int.tryParse(_ageCtrl.text.trim()) ?? 0;
    final phone = _phoneCtrl.text.trim();
    final emergency = _emergencyCtrl.text.trim();
    final address = _addressCtrl.text.trim();
    final pairing = _pairingCtrl.text.trim();

    final notifier = ref.read(authProvider.notifier);
    bool success;
    if (_role == UserRole.guardian) {
      success = await notifier.signupGuardian(
        name: name, age: age, phone: phone,
        emergencyContact: emergency, address: address, pin: _pin,
      );
    } else {
      success = await notifier.signupPerson(
        name: name, age: age, phone: phone,
        emergencyContact: emergency, address: address, pin: _pin,
        pairingCode: pairing,
      );
    }

    if (!mounted) return;

    if (!success) {
      final err = ref.read(authProvider).errorMessage ?? 'Signup failed.';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(err),
        backgroundColor: AppColors.critical,
        behavior: SnackBarBehavior.floating,
      ));
      setState(() { _pin = ''; _confirmPin = ''; _confirmingPin = false; });
      return;
    }

    final route = _role == UserRole.person ? AppRoutes.personHome : AppRoutes.guardianHome;
    Navigator.pushNamedAndRemoveUntil(context, route, (r) => false);
  }

  @override
Widget build(BuildContext context) {
  return Scaffold(
    body: Column(
      children: [
        Container(
          decoration: const BoxDecoration(
            gradient: AppColors.heroGradient,
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(36),
              bottomRight: Radius.circular(36),
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: _buildHeader(),
          ),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 28, 20, 20),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Center(child: _buildStep()),
                ),
              );
            },
          ),
        ),
      ],
    ),
  );
}

  Widget _buildHeader() {
  final headerData = _getHeaderData();
  return Padding(
    padding: const EdgeInsets.fromLTRB(4, 4, 4, 28),
    child: Column(
      children: [
        Row(
          children: [
            IconButton(
              onPressed: () {
                if (_step > 0) {
                  setState(() { _step--; _pin = ''; _confirmPin = ''; _confirmingPin = false; });
                } else {
                  Navigator.pop(context);
                }
              },
              icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.15),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Icon(headerData.icon, color: Colors.white, size: 26),
        ),
        const SizedBox(height: 12),
        Text(
          headerData.title,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white),
        ),
        if (headerData.subtitle.isNotEmpty) ...[
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              headerData.subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12.5, color: Colors.white.withOpacity(0.85)),
            ),
          ),
        ],
      ],
    ),
  );
}

  _HeaderData _getHeaderData() {
    switch (_step) {
      case 0:
        return const _HeaderData(
          Icons.people_rounded,
          'Who are you?',
          'Choose your role in the care network',
        );
      case 1:
        return const _HeaderData(
          Icons.person_outline_rounded,
          'Your Details',
          'Fill in your personal information',
        );
      case 2:
        return _HeaderData(
          Icons.lock_rounded,
          _confirmingPin ? 'Confirm Your PIN' : 'Set Your PIN',
          _confirmingPin ? 'Enter the same 4-digit PIN again' : 'Choose a 4-digit PIN to secure your account',
        );
      default:
        return const _HeaderData(Icons.person_add_alt_1_rounded, 'Create Account', '');
    }
  }

  Widget _buildStep() {
    switch (_step) {
      case 0:
        return _StepRole(selected: _role, onChanged: (r) => setState(() => _role = r), onNext: _nextStep);
      case 1:
        return _StepDetails(
          formKey: _formKey,
          nameCtrl: _nameCtrl,
          ageCtrl: _ageCtrl,
          phoneCtrl: _phoneCtrl,
          emergencyCtrl: _emergencyCtrl,
          addressCtrl: _addressCtrl,
          pairingCtrl: _pairingCtrl,
          role: _role,
          onNext: _nextStep,
        );
      case 2:
        return _StepPin(
          pin: _pin,
          confirmPin: _confirmPin,
          isConfirming: _confirmingPin,
          onDigit: _onDigit,
          onDelete: _onDelete,
        );
      default:
        return const SizedBox();
    }
  }
}

class _HeaderData {
  final IconData icon;
  final String title;
  final String subtitle;
  const _HeaderData(this.icon, this.title, this.subtitle);
}

// ─── Step 1: Role selection ───────────────────────────────────────────────────

class _StepRole extends StatelessWidget {
  final UserRole selected;
  final ValueChanged<UserRole> onChanged;
  final VoidCallback onNext;

  const _StepRole({required this.selected, required this.onChanged, required this.onNext});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 4),
        _RoleOption(
          icon: Icons.elderly_rounded,
          title: 'Person',
          subtitle: 'I live at home and need monitoring & assistance',
          color: AppColors.primary,
          selected: selected == UserRole.person,
          onTap: () => onChanged(UserRole.person),
        ),
        const SizedBox(height: 14),
        _RoleOption(
          icon: Icons.support_agent_rounded,
          title: 'Guardian',
          subtitle: 'I monitor and provide care for a person',
          color: AppColors.primaryDark,
          selected: selected == UserRole.guardian,
          onTap: () => onChanged(UserRole.guardian),
        ),
        const SizedBox(height: 32),
        ElevatedButton(
          onPressed: onNext,
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Continue'),
            ],
          ),
        ),
      ],
    );
  }
}

class _RoleOption extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  const _RoleOption({
    required this.icon, required this.title, required this.subtitle,
    required this.color, required this.selected, required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: selected ? color.withOpacity(0.06) : AppColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: selected ? color : AppColors.border, width: selected ? 2 : 1),
        boxShadow: selected
            ? [BoxShadow(color: color.withOpacity(0.1), blurRadius: 12, offset: const Offset(0, 4))]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: selected ? color : color.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icon, color: selected ? Colors.white : color, size: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: selected ? color : AppColors.textPrimary)),
                      const SizedBox(height: 3),
                      Text(subtitle, style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary)),
                    ],
                  ),
                ),
                if (selected) Icon(Icons.check_circle_rounded, color: color, size: 22),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Step 2: Personal details ─────────────────────────────────────────────────

class _StepDetails extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController nameCtrl, ageCtrl, phoneCtrl, emergencyCtrl, addressCtrl, pairingCtrl;
  final UserRole role;
  final VoidCallback onNext;

  const _StepDetails({
    required this.formKey,
    required this.nameCtrl, required this.ageCtrl, required this.phoneCtrl,
    required this.emergencyCtrl, required this.addressCtrl, required this.pairingCtrl,
    required this.role, required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 4),
          const _FieldLabel('Full Name'),
          TextFormField(
            controller: nameCtrl,
            decoration: const InputDecoration(hintText: 'Enter Your Name', prefixIcon: Icon(Icons.person_outline_rounded)),
            validator: (v) => v == null || v.trim().isEmpty ? 'Please enter your name' : null,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _FieldLabel('Phone Number'),
                    TextFormField(
                      controller: phoneCtrl,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(hintText: '+92xxx-xxxxxxx', prefixIcon: Icon(Icons.phone_outlined)),
                      validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _FieldLabel('Age'),
                    TextFormField(
                      controller: ageCtrl,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: const InputDecoration(hintText: 'Enter Your Age'),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return 'Required';
                        final n = int.tryParse(v);
                        if (n == null || n < 1 || n > 120) return 'Invalid';
                        return null;
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const _FieldLabel('Emergency Contact'),
          TextFormField(
            controller: emergencyCtrl,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(hintText: 'Emergency phone number', prefixIcon: Icon(Icons.emergency_rounded)),
            validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
          ),
          const SizedBox(height: 16),
          const _FieldLabel('Home Address'),
          TextFormField(
            controller: addressCtrl,
            maxLines: 2,
            decoration: const InputDecoration(hintText: 'Enter Your Address', prefixIcon: Icon(Icons.home_outlined)),
            validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
          ),

          // ── Pairing code field (person only) ──────────────────────────────
          if (role == UserRole.person) ...[
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.primary.withOpacity(0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(children: [
                    Icon(Icons.link_rounded, color: AppColors.primary, size: 16),
                    SizedBox(width: 6),
                    Text('Connect to Your Guardian', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.primaryDark)),
                  ]),
                  const SizedBox(height: 4),
                  const Text(
                    'Ask your guardian for their pairing code and enter it below to link your accounts.',
                    style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: pairingCtrl,
                    textCapitalization: TextCapitalization.characters,
                    decoration: const InputDecoration(
                      hintText: 'Enter the Code',
                      filled: true,
                    ),
                    style: const TextStyle(letterSpacing: 2, fontWeight: FontWeight.w700, fontSize: 16),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'Pairing code is required';
                      if (v.trim().length < 7) return 'Enter the full code (e.g. 7K9-QXR2)';
                      return null;
                    },
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 28),
          ElevatedButton(
            onPressed: onNext,
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Set My PIN'),
                SizedBox(width: 8),
                Icon(Icons.lock_outline_rounded, size: 18),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
    );
  }
}

// ─── Step 3: PIN setup ────────────────────────────────────────────────────────

class _StepPin extends StatelessWidget {
  final String pin;
  final String confirmPin;
  final bool isConfirming;
  final void Function(String) onDigit;
  final VoidCallback onDelete;

  const _StepPin({
    required this.pin, required this.confirmPin,
    required this.isConfirming, required this.onDigit, required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 16),
        PinPad(pin: isConfirming ? confirmPin : pin, onDigit: onDigit, onDelete: onDelete),
        if (isConfirming && confirmPin.isEmpty) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(12)),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.info_outline_rounded, color: AppColors.primary, size: 16),
                SizedBox(width: 8),
                Text('Now re-enter your PIN to confirm', style: TextStyle(fontSize: 13, color: AppColors.primaryDark)),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
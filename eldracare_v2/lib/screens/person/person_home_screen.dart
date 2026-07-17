import 'package:eldracare/screens/person/person_alerts_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../widgets/eldra_bottom_nav.dart';
import '../person/person_dashboard_screen.dart';
import '../person/person_profile_screen.dart';

class PersonHomeScreen extends ConsumerStatefulWidget {
  const PersonHomeScreen({super.key});

  @override
  ConsumerState<PersonHomeScreen> createState() => _PersonHomeScreenState();
}

class _PersonHomeScreenState extends ConsumerState<PersonHomeScreen> {
  int _index = 0;

  void _goTo(int i) => setState(() => _index = i);

  @override
  Widget build(BuildContext context) {
    final tabs = [
      PersonDashboardScreen(onSeeAlerts: () => _goTo(1), onOpenProfile: () => _goTo(2)),
      PersonAlertsScreen(onBack: () => _goTo(0)),
      PersonProfileScreen(onSeeAlerts: () => _goTo(1), onBack: () => _goTo(0)),
    ];

    return Scaffold(
      extendBody: true,
      body: SafeArea(
        bottom: false,
        child: IndexedStack(index: _index, children: tabs),
      ),
      bottomNavigationBar: EldraBottomNav(currentIndex: _index, onTap: _goTo),
    );
  }
}
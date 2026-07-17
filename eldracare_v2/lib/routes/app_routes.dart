import 'package:flutter/material.dart';

import '../models/app_user.dart';
import '../screens/overview_screen.dart';
import '../screens/welcome_screen.dart';
import '../screens/auth/pin_login_screen.dart';
import '../screens/auth/signup_screen.dart';
import '../screens/person/person_home_screen.dart';
import '../screens/guardian/guardian_home_screen.dart';

// ─── Route Names ──────────────────────────────────────────────────────────────

class AppRoutes {
  AppRoutes._();

  static const String overview        = '/';
  static const String welcome         = '/welcome';
  static const String pinLogin        = '/pin-login';
  static const String signup          = '/signup';

  // guardian
  static const String guardianHome      = '/guardian/home';

  // person
  static const String personHome      = '/person/home';

  // ─── Route Generator ────────────────────────────────────────────────────────

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case overview:
        return _fade(const OverviewScreen());

      case welcome:
        return _slide(const WelcomeScreen());

      case pinLogin:
        final role = settings.arguments as UserRole? ?? UserRole.person;
        return _slide(PinLoginScreen(role: role));

      case signup:
        return _slide(const SignupScreen());

      case personHome:
        return _slide(const PersonHomeScreen());

      case guardianHome:
        return _slide(const GuardianHomeScreen());

      default:
        return _fade(const OverviewScreen());
    }
  }

  // ─── Private Transitions ────────────────────────────────────────────────────

  static PageRouteBuilder _fade(Widget page) => PageRouteBuilder(
        pageBuilder: (_, __, ___) => page,
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
        transitionDuration: const Duration(milliseconds: 300),
      );

  static PageRouteBuilder _slide(Widget page) => PageRouteBuilder(
        pageBuilder: (_, __, ___) => page,
        transitionsBuilder: (_, anim, secondaryAnim, child) {
          // Incoming: slides in from right
          final slideIn = Tween<Offset>(
            begin: const Offset(1, 0),
            end: Offset.zero,
          ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOut));
          final slideOut = Tween<Offset>(
            begin: Offset.zero,
            end: const Offset(0.25, 0),
          ).animate(CurvedAnimation(parent: secondaryAnim, curve: Curves.easeIn));

          return SlideTransition(
            position: slideOut,
            child: SlideTransition(position: slideIn, child: child),
          );
        },
        transitionDuration: const Duration(milliseconds: 300),
        reverseTransitionDuration: const Duration(milliseconds: 280),
      );
}
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/app_user.dart';
import '../services/firebase_auth_service.dart';

// ─── State ────────────────────────────────────────────────────────────────────

class AuthState {
  final AppUser? currentUser;
  final bool isAuthenticated;
  final bool isLoading;
  final String? errorMessage;

  const AuthState({
    this.currentUser,
    this.isAuthenticated = false,
    this.isLoading = false,
    this.errorMessage,
  });

  AuthState copyWith({
    AppUser? currentUser,
    bool? isAuthenticated,
    bool? isLoading,
    String? errorMessage,
  }) {
    return AuthState(
      currentUser: currentUser ?? this.currentUser,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }
}

// ─── Notifier ─────────────────────────────────────────────────────────────────

class AuthNotifier extends Notifier<AuthState> {
  final _service = FirebaseAuthService.instance;

  @override
  AuthState build() => const AuthState();

  Future<bool> login(UserRole role, String pin) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final user = await _service.signIn(role, pin);
      if (user != null) {
        state = AuthState(currentUser: user, isAuthenticated: true);
        return true;
      }
      state = state.copyWith(isLoading: false, errorMessage: 'Incorrect PIN. Try again.');
      return false;
    } catch (e, st) {
      // ignore: avoid_print
      print('LOGIN ERROR ==> $e');
      // ignore: avoid_print
      print(st);
      state = state.copyWith(isLoading: false, errorMessage: 'Could not sign in. Check your connection.');
      return false;
    }
  }

  void logout() {
    _service.signOut();
    state = const AuthState();
  }

  void clearError() {
    state = state.copyWith(errorMessage: null);
  }

  Future<void> updatePerson(AppUser updated) async {
    await _service.updateProfile(updated);
    if (state.currentUser?.role == UserRole.person) {
      state = state.copyWith(currentUser: updated);
    }
  }

  Future<void> updateGuardian(AppUser updated) async {
    await _service.updateProfile(updated);
    if (state.currentUser?.role == UserRole.guardian) {
      state = state.copyWith(currentUser: updated);
    }
  }

  Future<bool> signupGuardian({
    required String name,
    required int age,
    required String phone,
    required String emergencyContact,
    required String address,
    required String pin,
  }) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final user = await _service.signUpGuardian(
        name: name, age: age, phone: phone,
        emergencyContact: emergencyContact, address: address, pin: pin,
      );
      state = AuthState(currentUser: user, isAuthenticated: true);
      return true;
    } catch (e, st) {
      // ignore: avoid_print
      print('SIGNUP GUARDIAN ERROR ==> $e');
      // ignore: avoid_print
      print(st);
      state = state.copyWith(isLoading: false, errorMessage: 'Signup failed. Check your connection.');
      return false;
    }
  }

  Future<bool> signupPerson({
    required String name,
    required int age,
    required String phone,
    required String emergencyContact,
    required String address,
    required String pin,
    required String pairingCode,
  }) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final user = await _service.signUpPerson(
        name: name, age: age, phone: phone,
        emergencyContact: emergencyContact, address: address, pin: pin,
        pairingCode: pairingCode,
      );
      state = AuthState(currentUser: user, isAuthenticated: true);
      return true;
    } catch (e, st) {
      // ignore: avoid_print
      print('SIGNUP PERSON ERROR ==> $e');
      // ignore: avoid_print
      print(st);
      final msg = e.toString().contains('invalid-pairing-code')
          ? 'Invalid pairing code. Please ask your guardian for the correct code.'
          : 'Signup failed. Check your connection.';
      state = state.copyWith(isLoading: false, errorMessage: msg);
      return false;
    }
  }

  /// Called by OverviewScreen to rehydrate state from a persisted Firebase session.
  void restoreSession(AppUser user) {
    state = AuthState(currentUser: user, isAuthenticated: true);
  }

  Future<bool> changePersonPin(String personId, String newPin) =>
      _service.changePersonPin(personId, newPin);

  /// Regenerates the guardian's pairing code and updates local state.
  Future<String?> regeneratePairingCode() async {
    final guardian = state.currentUser;
    if (guardian == null || guardian.role != UserRole.guardian) return null;
    try {
      final newCode = await _service.regeneratePairingCode(guardian);
      final updated = guardian.copyWith(pairingCode: newCode);
      state = state.copyWith(currentUser: updated);
      return newCode;
    } catch (_) {
      return null;
    }
  }
}

// ─── Providers ────────────────────────────────────────────────────────────────

final authProvider = NotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);

final currentUserProvider = Provider<AppUser?>(
  (ref) => ref.watch(authProvider).currentUser,
);
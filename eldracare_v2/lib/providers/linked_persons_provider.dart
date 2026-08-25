import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/app_user.dart';
import '../services/firebase_auth_service.dart';

/// Live stream of every person linked to the currently signed-in guardian.
/// Powers the "linked persons" dropdown on the guardian profile screen,
/// alert sender names, and the dashboard's call button.
final linkedPersonsProvider = StreamProvider<List<AppUser>>((ref) {
  return FirebaseAuthService.instance.watchLinkedPersons();
});

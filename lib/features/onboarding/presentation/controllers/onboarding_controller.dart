import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/auth_repository.dart';

class SessionLockNotifier extends StateNotifier<bool> {
  SessionLockNotifier() : super(true);

  void unlock() => state = false;
  void lock() => state = true;
}

final sessionLockedProvider = StateNotifierProvider<SessionLockNotifier, bool>(
  (ref) => SessionLockNotifier(),
);

final pendingRouteAfterUnlockProvider = StateProvider<String?>((ref) => null);

final profileNameProvider = StateProvider<String>((ref) {
  return ref.watch(authRepositoryProvider).profileName;
});

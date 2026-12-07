import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/router/app_router.dart';
import 'core/router/app_routes.dart';
import 'core/services/local_notification_service.dart';
import 'core/services/preferences_service.dart';
import 'features/app_update/background/update_check_worker.dart';
import 'features/onboarding/presentation/controllers/onboarding_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID', null);

  final sharedPrefs = await SharedPreferences.getInstance();
  final prefsService = PreferencesService(sharedPrefs);

  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(sharedPrefs),
      localNotificationServiceProvider.overrideWithValue(
        LocalNotificationService.instance,
      ),
    ],
  );

  final notifService = LocalNotificationService.instance;
  try {
    await notifService.initialize(
      onTap: (payload) {
        if (payload == AppRoutes.appUpdate) {
          final isLocked = container.read(sessionLockedProvider);
          if (prefsService.isPinLockEnabled && isLocked) {
            container.read(pendingRouteAfterUnlockProvider.notifier).state =
                AppRoutes.appUpdate;
            return;
          }
          final ctx = rootNavigatorKey.currentContext;
          if (ctx != null) {
            GoRouter.of(ctx).push(AppRoutes.appUpdate);
          }
        }
      },
    );
  } catch (_) {}

  try {
    await UpdateCheckWorker.initializeAndSchedule(
      enabled: prefsService.isUpdateNotifEnabled,
    );
  } catch (_) {}

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const JufaStoreApp(),
    ),
  );
}

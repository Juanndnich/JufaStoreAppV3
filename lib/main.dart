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
import 'features/app_update/data/native_update_bridge.dart';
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

  const allowedNotifRoutes = {
    AppRoutes.appUpdate,
    AppRoutes.stock,
    AppRoutes.investors,
    AppRoutes.notifications,
    AppRoutes.webOrders,
    AppRoutes.subscriptions,
    AppRoutes.unpaidSales,
    AppRoutes.monthlyReport,
  };

  void handleNotificationRoute(String? payload) {
    if (payload != null && allowedNotifRoutes.contains(payload)) {
      final isLocked = container.read(sessionLockedProvider);
      if (prefsService.isPinLockEnabled && isLocked) {
        container.read(pendingRouteAfterUnlockProvider.notifier).state =
            payload;
        return;
      }
      final ctx = rootNavigatorKey.currentContext;
      if (ctx != null) {
        if (payload == AppRoutes.stock) {
          GoRouter.of(ctx).go(payload);
        } else {
          GoRouter.of(ctx).push(payload);
        }
      }
    }
  }

  NativeUpdateBridge.listenForNativeRoutes(handleNotificationRoute);

  final notifService = LocalNotificationService.instance;
  try {
    await notifService.initialize(onTap: handleNotificationRoute);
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

import 'dart:async';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/config/app_constants.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_controller.dart';
import 'core/widgets/connectivity_banner.dart';
import 'core/widgets/seamless_banner_background.dart';
import 'features/app_update/background/update_check_worker.dart';
import 'features/app_update/data/native_update_bridge.dart';
import 'features/notifications/data/notification_repository.dart';
import 'features/notifications/data/smart_reminder_service.dart';
import 'features/onboarding/data/auth_repository.dart';
import 'features/onboarding/presentation/controllers/onboarding_controller.dart';

class JufaStoreApp extends ConsumerStatefulWidget {
  const JufaStoreApp({super.key});

  @override
  ConsumerState<JufaStoreApp> createState() => _JufaStoreAppState();
}

class _JufaStoreAppState extends ConsumerState<JufaStoreApp> {
  late final AppLifecycleListener _lifecycleListener;
  DateTime? _pausedAt;

  static const Duration _autoLockGrace = Duration(seconds: 60);

  @override
  void initState() {
    super.initState();
    UpdateCheckWorker.attachNotificationRecorder(({
      required String title,
      required String body,
      required String payload,
    }) async {
      await ref
          .read(notificationRepositoryProvider)
          .addNotification(
            title: title,
            body: body,
            category: 'update',
            payload: payload,
          );
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(
        NativeUpdateBridge.syncPendingBackgroundNotification(
          ref.read(notificationRepositoryProvider),
        ),
      );
      unawaited(ref.read(smartReminderServiceProvider).checkDailyReminders());
    });

    _lifecycleListener = AppLifecycleListener(
      onPause: () {
        _pausedAt = DateTime.now();
      },
      onResume: () {
        final pausedAt = _pausedAt;
        _pausedAt = null;
        if (pausedAt != null &&
            DateTime.now().difference(pausedAt) >= _autoLockGrace) {
          final auth = ref.read(authRepositoryProvider);
          if (auth.isOnboardingDone && auth.isPinLockEnabled) {
            ref.read(sessionLockedProvider.notifier).lock();
          }
        }
        unawaited(
          NativeUpdateBridge.syncPendingBackgroundNotification(
            ref.read(notificationRepositoryProvider),
          ),
        );
        unawaited(UpdateCheckWorker.checkSilentlyAndNotify());
        unawaited(ref.read(smartReminderServiceProvider).checkDailyReminders());
      },
    );
  }

  @override
  void dispose() {
    _lifecycleListener.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(appRouterProvider);
    final appearance = ref.watch(appAppearanceProvider);

    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.buildLightTheme(appearance),
      darkTheme: AppTheme.buildDarkTheme(appearance),
      themeMode: appearance.themeMode,
      scrollBehavior: const _SmoothScrollBehavior(),
      routerConfig: router,
      locale: const Locale('id', 'ID'),
      supportedLocales: const [Locale('id', 'ID'), Locale('en', 'US')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) {
        return SeamlessBannerBackground(
          child: ConnectivityBannerOverlay(
            child: child ?? const SizedBox.shrink(),
          ),
        );
      },
    );
  }
}

class _SmoothScrollBehavior extends MaterialScrollBehavior {
  const _SmoothScrollBehavior();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    // Native Android clamping physics: firm stop at edges, never over-stretches
    // way down the screen like iOS bouncing physics on short pages.
    return const ClampingScrollPhysics();
  }
}

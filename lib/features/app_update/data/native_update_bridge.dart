import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/router/app_routes.dart';
import '../../notifications/data/notification_repository.dart';

class NativeUpdateBridge {
  const NativeUpdateBridge._();

  static const MethodChannel _channel = MethodChannel(
    'com.jufastore.app/native_update',
  );

  static const String _keyPendingTitle = 'pending_native_update_title';
  static const String _keyPendingBody = 'pending_native_update_body';

  static Future<void> scheduleBackgroundCheck() async {
    try {
      await _channel.invokeMethod<bool>('scheduleBackgroundCheck');
    } catch (_) {
      // Non-Android platform or channel unavailable during unit tests.
    }
  }

  static Future<void> cancelBackgroundCheck() async {
    try {
      await _channel.invokeMethod<bool>('cancelBackgroundCheck');
    } catch (_) {}
  }

  static Future<String?> consumeInitialRoute() async {
    try {
      return await _channel.invokeMethod<String>('consumeInitialRoute');
    } catch (_) {
      return null;
    }
  }

  static void listenForNativeRoutes(void Function(String route) onRoute) {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'onNativeRoute') {
        final route = call.arguments as String?;
        if (route != null && route.startsWith('/')) {
          onRoute(route);
        }
      }
    });
  }

  /// Syncs any update notification posted natively while the app was closed
  /// into the local Drift `AppNotifications` history table.
  static Future<void> syncPendingBackgroundNotification(
    NotificationRepository notifRepo,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.reload();
      final title = prefs.getString(_keyPendingTitle);
      final body = prefs.getString(_keyPendingBody);
      if (title != null && title.isNotEmpty) {
        await notifRepo.addNotification(
          title: title,
          body: body ?? 'Versi terbaru tersedia di GitHub Releases.',
          category: 'update',
          payload: AppRoutes.appUpdate,
        );
        await prefs.remove(_keyPendingTitle);
        await prefs.remove(_keyPendingBody);
      }
    } catch (_) {}
  }
}

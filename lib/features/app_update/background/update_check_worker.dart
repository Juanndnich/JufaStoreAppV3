import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/services/local_notification_service.dart';
import '../../../core/services/preferences_service.dart';
import '../data/github_release_service.dart';
import '../data/native_update_bridge.dart';

typedef UpdateNotificationRecorder =
    Future<void> Function({
      required String title,
      required String body,
      required String payload,
    });

class UpdateCheckWorker {
  const UpdateCheckWorker._();

  static Timer? _periodicTimer;
  static bool _isChecking = false;
  static UpdateNotificationRecorder? _recordNotification;

  static void attachNotificationRecorder(UpdateNotificationRecorder recorder) {
    _recordNotification = recorder;
  }

  static Future<void> initializeAndSchedule({required bool enabled}) async {
    _periodicTimer?.cancel();
    _periodicTimer = null;

    if (!enabled) {
      await NativeUpdateBridge.cancelBackgroundCheck();
      return;
    }

    // Schedule native Android WorkManager periodic check (runs even when closed).
    await NativeUpdateBridge.scheduleBackgroundCheck();

    // Silent check shortly after launch and periodically while active.
    unawaited(checkSilentlyAndNotify());
    _periodicTimer = Timer.periodic(
      const Duration(hours: 4),
      (_) => unawaited(checkSilentlyAndNotify()),
    );
  }

  static Future<void> checkSilentlyAndNotify() async {
    if (_isChecking) return;
    _isChecking = true;
    try {
      final rawPrefs = await SharedPreferences.getInstance();
      final prefs = PreferencesService(rawPrefs);
      if (!prefs.isUpdateNotifEnabled) return;

      final releaseService = GithubReleaseService();
      final installed = await releaseService.getInstalledVersion();
      final latest = await releaseService.fetchLatestRelease();

      if (latest != null &&
          releaseService.isNewerVersion(installed, latest.cleanVersion) &&
          prefs.lastNotifiedVersion != latest.tagName) {
        final notif = LocalNotificationService.instance;
        await notif.initialize();
        final summary =
            latest.changelogLines.isNotEmpty
                ? '${latest.changelogLines.first} Ketuk untuk update.'
                : 'Versi ${latest.tagName} siap dipasang langsung di aplikasi.';
        await notif.showUpdateAvailable(
          version: latest.tagName,
          summary: summary,
        );
        if (_recordNotification != null) {
          await _recordNotification!(
            title: 'Pembaruan Aplikasi ${latest.tagName}',
            body: summary,
            payload: AppRoutes.appUpdate,
          );
        }
        await prefs.setLastNotifiedVersion(latest.tagName);
      }
    } catch (_) {
      // Offline or rate-limited; retry next check silently.
    } finally {
      _isChecking = false;
    }
  }
}

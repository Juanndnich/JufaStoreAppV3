import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../config/app_constants.dart';

class LocalNotificationService {
  LocalNotificationService();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;
  void Function(String? payload)? onSelectNotification;

  static const RawResourceAndroidNotificationSound _customSound =
      RawResourceAndroidNotificationSound(AppConstants.customNotificationSound);

  Future<void> initialize({void Function(String? payload)? onTap}) async {
    onSelectNotification = onTap;
    if (_initialized) return;

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: androidInit);

    await _plugin.initialize(
      settings,
      onDidReceiveNotificationResponse: (response) {
        onSelectNotification?.call(response.payload);
      },
    );

    final androidPlugin =
        _plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();
    await androidPlugin?.createNotificationChannel(
      const AndroidNotificationChannel(
        AppConstants.updateNotificationChannelId,
        AppConstants.updateNotificationChannelName,
        description: AppConstants.updateNotificationChannelDesc,
        importance: Importance.high,
        playSound: true,
        sound: _customSound,
      ),
    );
    await androidPlugin?.requestNotificationsPermission();

    _initialized = true;
  }

  Future<void> showUpdateAvailable({
    required String version,
    required String summary,
  }) async {
    if (!_initialized) {
      await initialize();
    }

    const androidDetails = AndroidNotificationDetails(
      AppConstants.updateNotificationChannelId,
      AppConstants.updateNotificationChannelName,
      channelDescription: AppConstants.updateNotificationChannelDesc,
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
      sound: _customSound,
      styleInformation: BigTextStyleInformation(''),
    );

    await _plugin.show(
      1001,
      'Pembaruan ${AppConstants.appName} $version Tersedia',
      summary.isEmpty
          ? 'Versi terbaru siap diunduh langsung di dalam aplikasi.'
          : summary,
      const NotificationDetails(android: androidDetails),
      payload: '/app-update',
    );
  }
}

final localNotificationServiceProvider = Provider<LocalNotificationService>(
  (ref) => LocalNotificationService(),
);

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../config/app_constants.dart';

class LocalNotificationService {
  LocalNotificationService._();

  static final LocalNotificationService instance = LocalNotificationService._();

  factory LocalNotificationService() => instance;

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;
  void Function(String? payload)? onSelectNotification;
  String? _pendingLaunchPayload;

  static const RawResourceAndroidNotificationSound _customSound =
      RawResourceAndroidNotificationSound(AppConstants.customNotificationSound);

  String? consumePendingLaunchPayload() {
    final p = _pendingLaunchPayload;
    _pendingLaunchPayload = null;
    return p;
  }

  Future<void> initialize({void Function(String? payload)? onTap}) async {
    if (onTap != null) {
      onSelectNotification = onTap;
    }
    if (_initialized) return;

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: androidInit);

    await _plugin.initialize(
      settings,
      onDidReceiveNotificationResponse: (response) {
        onSelectNotification?.call(response.payload);
      },
    );

    final launchDetails = await _plugin.getNotificationAppLaunchDetails();
    if (launchDetails?.didNotificationLaunchApp == true) {
      _pendingLaunchPayload = launchDetails?.notificationResponse?.payload;
    }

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

    final bodyText =
        summary.isEmpty
            ? 'Versi terbaru siap diunduh langsung di dalam aplikasi.'
            : summary;

    final androidDetails = AndroidNotificationDetails(
      AppConstants.updateNotificationChannelId,
      AppConstants.updateNotificationChannelName,
      channelDescription: AppConstants.updateNotificationChannelDesc,
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
      sound: _customSound,
      styleInformation: BigTextStyleInformation(bodyText),
    );

    await _plugin.show(
      1001,
      'Pembaruan ${AppConstants.appName} $version Tersedia',
      bodyText,
      NotificationDetails(android: androidDetails),
      payload: '/app-update',
    );
  }

  Future<void> showReminder({
    required int id,
    required String title,
    required String body,
    String payload = '/notifications',
  }) async {
    if (!_initialized) {
      await initialize();
    }

    final androidDetails = AndroidNotificationDetails(
      AppConstants.updateNotificationChannelId,
      AppConstants.updateNotificationChannelName,
      channelDescription: AppConstants.updateNotificationChannelDesc,
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
      sound: _customSound,
      styleInformation: BigTextStyleInformation(body),
    );

    await _plugin.show(
      id,
      title,
      body,
      NotificationDetails(android: androidDetails),
      payload: payload,
    );
  }
}

final localNotificationServiceProvider = Provider<LocalNotificationService>(
  (ref) => LocalNotificationService(),
);

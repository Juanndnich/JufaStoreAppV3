class AppConstants {
  const AppConstants._();

  static const String appName = 'Jufa Store';
  static const String githubOwner = 'Juanndnich';
  static const String githubRepo = 'JufaStoreAppV3';

  static String get githubLatestReleaseUrl =>
      'https://api.github.com/repos/$githubOwner/$githubRepo/releases/latest';

  static const String updateNotificationChannelId = 'jufa_store_updates_v2';
  static const String updateNotificationChannelName = 'Pembaruan Aplikasi';
  static const String updateNotificationChannelDesc =
      'Notifikasi saat versi APK terbaru Jufa Store tersedia di GitHub Releases.';
  static const String customNotificationSound = 'notification';

  static const double gamepassTaxRate = 0.30;
}

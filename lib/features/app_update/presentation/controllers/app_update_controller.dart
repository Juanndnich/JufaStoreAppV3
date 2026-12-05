import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/services/preferences_service.dart';
import '../../../notifications/data/notification_repository.dart';
import '../../background/update_check_worker.dart';
import '../../data/github_release_service.dart';
import '../../domain/app_release_model.dart';

class AppUpdateState {
  const AppUpdateState({
    this.installedVersion = '1.0.0',
    this.latestRelease,
    this.hasUpdate = false,
    this.isChecking = false,
    this.isDownloading = false,
    this.downloadProgress = 0,
    this.errorMessage,
    this.updateNotifEnabled = true,
  });

  final String installedVersion;
  final AppReleaseModel? latestRelease;
  final bool hasUpdate;
  final bool isChecking;
  final bool isDownloading;
  final double downloadProgress;
  final String? errorMessage;
  final bool updateNotifEnabled;

  AppUpdateState copyWith({
    String? installedVersion,
    AppReleaseModel? latestRelease,
    bool? hasUpdate,
    bool? isChecking,
    bool? isDownloading,
    double? downloadProgress,
    String? errorMessage,
    bool clearError = false,
    bool? updateNotifEnabled,
  }) {
    return AppUpdateState(
      installedVersion: installedVersion ?? this.installedVersion,
      latestRelease: latestRelease ?? this.latestRelease,
      hasUpdate: hasUpdate ?? this.hasUpdate,
      isChecking: isChecking ?? this.isChecking,
      isDownloading: isDownloading ?? this.isDownloading,
      downloadProgress: downloadProgress ?? this.downloadProgress,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      updateNotifEnabled: updateNotifEnabled ?? this.updateNotifEnabled,
    );
  }
}

class AppUpdateController extends StateNotifier<AppUpdateState> {
  AppUpdateController(this._service, this._prefs, this._notifRepo)
    : super(AppUpdateState(updateNotifEnabled: _prefs.isUpdateNotifEnabled)) {
    _loadInstalledVersion();
  }

  final GithubReleaseService _service;
  final PreferencesService _prefs;
  final NotificationRepository _notifRepo;

  Future<void> _loadInstalledVersion() async {
    try {
      final ver = await _service.getInstalledVersion();
      state = state.copyWith(installedVersion: ver);
    } catch (_) {}
  }

  Future<void> checkForUpdates() async {
    state = state.copyWith(isChecking: true, clearError: true);
    try {
      final installed = await _service.getInstalledVersion();
      final release = await _service.fetchLatestRelease();
      final newer =
          release != null &&
          _service.isNewerVersion(installed, release.cleanVersion);
      state = state.copyWith(
        installedVersion: installed,
        latestRelease: release,
        hasUpdate: newer,
        isChecking: false,
      );
      if (newer && _prefs.lastNotifiedVersion != release.tagName) {
        await _notifRepo.addNotification(
          title: 'Pembaruan Aplikasi ${release.tagName}',
          body:
              release.changelogLines.isNotEmpty
                  ? release.changelogLines.first
                  : 'Versi ${release.tagName} tersedia di GitHub Releases. Ketuk untuk unduh APK.',
          category: 'update',
          payload: AppRoutes.appUpdate,
        );
        await _prefs.setLastNotifiedVersion(release.tagName);
      }
    } catch (e) {
      state = state.copyWith(
        isChecking: false,
        errorMessage:
            'Tidak dapat mengecek pembaruan. Pastikan HP terhubung ke internet.',
      );
    }
  }

  Future<void> downloadAndInstall() async {
    final release = state.latestRelease;
    if (release == null || state.isDownloading) return;

    state = state.copyWith(
      isDownloading: true,
      downloadProgress: 0,
      clearError: true,
    );
    try {
      final file = await _service.downloadApk(
        release: release,
        onProgress: (p) {
          state = state.copyWith(downloadProgress: p);
        },
      );
      state = state.copyWith(isDownloading: false, downloadProgress: 1.0);
      await _service.installApk(file);
    } catch (e) {
      state = state.copyWith(
        isDownloading: false,
        errorMessage: e.toString().replaceFirst('Bad state: ', ''),
      );
    }
  }

  Future<void> toggleUpdateNotification(bool enabled) async {
    await _prefs.setUpdateNotifEnabled(enabled);
    state = state.copyWith(updateNotifEnabled: enabled);
    try {
      await UpdateCheckWorker.initializeAndSchedule(enabled: enabled);
    } catch (_) {}
  }
}

final appUpdateControllerProvider =
    StateNotifierProvider<AppUpdateController, AppUpdateState>((ref) {
      return AppUpdateController(
        ref.watch(githubReleaseServiceProvider),
        ref.watch(preferencesServiceProvider),
        ref.watch(notificationRepositoryProvider),
      );
    });

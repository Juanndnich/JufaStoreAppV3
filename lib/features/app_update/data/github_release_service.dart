import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_filex/open_filex.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pub_semver/pub_semver.dart';
import '../../../core/config/app_constants.dart';
import '../domain/app_release_model.dart';

class GithubReleaseService {
  GithubReleaseService({Dio? dio}) : _dio = dio ?? Dio();

  final Dio _dio;

  Future<String> getInstalledVersion() async {
    final info = await PackageInfo.fromPlatform();
    return info.version;
  }

  Future<AppReleaseModel?> fetchLatestRelease() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        AppConstants.githubLatestReleaseUrl,
        options: Options(
          headers: {
            'Accept': 'application/vnd.github+json',
            'User-Agent': 'JufaStore-Android',
          },
          receiveTimeout: const Duration(seconds: 12),
          sendTimeout: const Duration(seconds: 12),
        ),
      );

      final data = response.data;
      if (data == null) return null;

      final tag = (data['tag_name'] as String?)?.trim() ?? '';
      if (tag.isEmpty) return null;

      final cleanVersion = tag.replaceFirst(RegExp(r'^[vV]'), '');
      final body = (data['body'] as String?)?.trim() ?? '';
      final publishedRaw = data['published_at'] as String?;
      final assets = (data['assets'] as List<dynamic>?) ?? [];

      String? apkUrl;
      int apkSize = 0;
      String apkName = 'jufa-store-$tag.apk';

      for (final asset in assets) {
        if (asset is Map<String, dynamic>) {
          final name = (asset['name'] as String?) ?? '';
          if (name.toLowerCase().endsWith('.apk')) {
            apkUrl = asset['browser_download_url'] as String?;
            apkSize = (asset['size'] as int?) ?? 0;
            apkName = name;
            break;
          }
        }
      }

      return AppReleaseModel(
        tagName: tag,
        cleanVersion: cleanVersion,
        releaseNotes: body,
        publishedAt:
            publishedRaw != null ? DateTime.tryParse(publishedRaw) : null,
        apkDownloadUrl: apkUrl,
        apkSizeBytes: apkSize,
        apkFileName: apkName,
      );
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        return null;
      }
      rethrow;
    }
  }

  bool isNewerVersion(String installed, String remote) {
    try {
      final vLocal = Version.parse(
        installed.replaceFirst(RegExp(r'^[vV]'), ''),
      );
      final vRemote = Version.parse(remote.replaceFirst(RegExp(r'^[vV]'), ''));
      return vRemote > vLocal;
    } catch (_) {
      return remote != installed;
    }
  }

  Future<File> downloadApk({
    required AppReleaseModel release,
    required void Function(double progress) onProgress,
  }) async {
    final url = release.apkDownloadUrl;
    if (url == null || url.isEmpty) {
      throw StateError(
        'File APK belum tersedia pada rilis ${release.tagName}.',
      );
    }

    final dir = await getTemporaryDirectory();
    final savePath = p.join(dir.path, release.apkFileName);
    final partPath = '$savePath.part';
    final partFile = File(partPath);
    if (await partFile.exists()) {
      await partFile.delete();
    }

    try {
      await _dio.download(
        url,
        partPath,
        options: Options(
          headers: {'User-Agent': 'JufaStore-Android'},
          receiveTimeout: const Duration(minutes: 5),
        ),
        onReceiveProgress: (received, total) {
          if (total > 0) {
            onProgress((received / total).clamp(0.0, 1.0));
          }
        },
      );
      final targetFile = File(savePath);
      if (await targetFile.exists()) {
        await targetFile.delete();
      }
      return await partFile.rename(savePath);
    } catch (_) {
      if (await partFile.exists()) {
        await partFile.delete();
      }
      rethrow;
    }
  }

  Future<void> installApk(File apkFile) async {
    final result = await OpenFilex.open(
      apkFile.path,
      type: 'application/vnd.android.package-archive',
    );
    if (result.type != ResultType.done) {
      throw StateError('Gagal membuka installer Android: ${result.message}');
    }
  }
}

final githubReleaseServiceProvider = Provider<GithubReleaseService>((ref) {
  return GithubReleaseService();
});

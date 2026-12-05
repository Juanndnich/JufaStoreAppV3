class AppReleaseModel {
  const AppReleaseModel({
    required this.tagName,
    required this.cleanVersion,
    required this.releaseNotes,
    required this.publishedAt,
    required this.apkDownloadUrl,
    required this.apkSizeBytes,
    required this.apkFileName,
  });

  final String tagName;
  final String cleanVersion;
  final String releaseNotes;
  final DateTime? publishedAt;
  final String? apkDownloadUrl;
  final int apkSizeBytes;
  final String apkFileName;

  String get formattedSize {
    if (apkSizeBytes <= 0) return '-';
    final mb = apkSizeBytes / (1024 * 1024);
    return '${mb.toStringAsFixed(1).replaceAll('.', ',')} MB';
  }

  List<String> get changelogLines {
    return releaseNotes
        .split('\n')
        .map((line) => line.replaceFirst(RegExp(r'^[-*+•]\s*'), '').trim())
        .where((line) => line.isNotEmpty)
        .toList();
  }
}

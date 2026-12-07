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
        .map((raw) {
          var line = raw.trim();
          // Skip auto-generated GitHub boilerplate headings / compare links
          if (line.startsWith('## ') ||
              line.startsWith('# ') ||
              line.toLowerCase().startsWith('**full changelog**') ||
              line.toLowerCase() == "what's changed") {
            return '';
          }
          line = line.replaceFirst(RegExp(r'^[-*+•]\s*'), '');
          line = line.replaceAll('**', '').replaceAll('`', '').trim();
          return line;
        })
        .where((line) => line.isNotEmpty)
        .toList();
  }
}

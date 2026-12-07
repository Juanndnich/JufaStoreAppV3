import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_ext.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/micro_badge.dart';
import '../../../../core/widgets/primary_lime_button.dart';
import '../../../../core/widgets/surface_card.dart';
import '../controllers/app_update_controller.dart';

class AppUpdateScreen extends ConsumerStatefulWidget {
  const AppUpdateScreen({super.key});

  @override
  ConsumerState<AppUpdateScreen> createState() => _AppUpdateScreenState();
}

class _AppUpdateScreenState extends ConsumerState<AppUpdateScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref.read(appUpdateControllerProvider.notifier).checkForUpdates(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appUpdateControllerProvider);
    final ctrl = ref.read(appUpdateControllerProvider.notifier);
    final release = state.latestRelease;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft, size: 20),
          onPressed: () => context.pop(),
        ),
        title: const Text('Pembaruan Aplikasi'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: MicroBadge(
                label: 'v${state.installedVersion}',
                tone: MicroBadgeTone.neutral,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: context.accent,
          backgroundColor: context.surfaceCard,
          onRefresh: ctrl.checkForUpdates,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: ClampingScrollPhysics(),
            ),
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
          children: [
            SurfaceCard(
              borderColor:
                  state.hasUpdate ? context.accentBorder : context.subtleBorder,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              state.isChecking
                                  ? 'Mengecek Pembaruan...'
                                  : state.hasUpdate
                                  ? 'Versi Terbaru Tersedia'
                                  : 'Aplikasi Sudah Terbaru',
                              style: AppTypography.cardHeading.copyWith(
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              release != null
                                  ? 'Jufa Store ${release.tagName}  |  ${release.formattedSize}'
                                  : 'Terpasang v${state.installedVersion}',
                              style: AppTypography.micro,
                            ),
                          ],
                        ),
                      ),
                      MicroBadge(
                        label: state.hasUpdate ? 'Update Baru' : 'Terbaru',
                        tone:
                            state.hasUpdate
                                ? MicroBadgeTone.lime
                                : MicroBadgeTone.neutral,
                      ),
                    ],
                  ),
                  if (state.isDownloading) ...[
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Mengunduh pembaruan APK...',
                          style: AppTypography.micro,
                        ),
                        Text(
                          '${(state.downloadProgress * 100).round()}%',
                          style: AppTypography.caption.copyWith(
                            color: context.accentText,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: Container(
                        height: 8,
                        width: double.infinity,
                        color: context.surfaceInput,
                        alignment: Alignment.centerLeft,
                        child: FractionallySizedBox(
                          widthFactor: state.downloadProgress.clamp(0.0, 1.0),
                          child: Container(
                            decoration: context.accentFillDecoration(
                              borderRadius: 4,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  PrimaryLimeButton(
                    label:
                        state.hasUpdate
                            ? 'Unduh & Pasang Sekarang'
                            : 'Cek Pembaruan Sekarang',
                    isLoading: state.isChecking || state.isDownloading,
                    onPressed:
                        state.hasUpdate
                            ? ctrl.downloadAndInstall
                            : ctrl.checkForUpdates,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Update langsung di dalam aplikasi via GitHub Releases. Data stock & transaksi lokal tetap aman.',
                    style: AppTypography.micro,
                  ),
                  if (state.errorMessage != null) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.warningBg,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.warningBorder),
                      ),
                      child: Text(
                        state.errorMessage!,
                        style: AppTypography.micro.copyWith(
                          color: AppColors.warningText,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (release != null) ...[
              const SizedBox(height: 14),
              SurfaceCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Apa yang Baru di ${release.tagName}',
                          style: AppTypography.cardHeading,
                        ),
                        if (release.publishedAt != null)
                          Text(
                            DateFormatter.shortDate(release.publishedAt!),
                            style: AppTypography.micro,
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    if (release.changelogLines.isEmpty)
                      const Text(
                        'Peningkatan stabilitas dan perbaikan minor.',
                        style: AppTypography.label,
                      )
                    else
                      ...release.changelogLines.map(
                        (line) => Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: context.surfaceInput,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '+',
                                style: AppTypography.caption.copyWith(
                                  color: context.accentText,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(line, style: AppTypography.label),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 14),
            SurfaceCard(
              padding: const EdgeInsets.all(14),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: context.surfaceInput,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Notifikasi Pembaruan HP',
                            style: AppTypography.bodyMedium,
                          ),
                          Text(
                            'Cek otomatis di latar belakang tiap 15 mnt meski app ditutup',
                            style: AppTypography.micro,
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: state.updateNotifEnabled,
                      onChanged: ctrl.toggleUpdateNotification,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/services/preferences_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_controller.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/dark_alert_dialog.dart';
import '../../../../core/widgets/micro_badge.dart';
import '../../../../core/widgets/surface_card.dart';
import '../../../dashboard/presentation/controllers/dashboard_controller.dart';
import '../../../onboarding/presentation/controllers/onboarding_controller.dart';
import '../../../sales/presentation/controllers/sales_controller.dart';
import '../../../stock/presentation/controllers/stock_controller.dart';
import '../../data/backup_restore_service.dart';
import '../controllers/settings_controller.dart';

class BackupSyncScreen extends ConsumerStatefulWidget {
  const BackupSyncScreen({super.key});

  @override
  ConsumerState<BackupSyncScreen> createState() => _BackupSyncScreenState();
}

class _BackupSyncScreenState extends ConsumerState<BackupSyncScreen> {
  bool _busy = false;

  Future<void> _exportBackup() async {
    setState(() => _busy = true);
    try {
      await ref.read(backupRestoreServiceProvider).exportBackupToFile();
      if (!mounted) return;
      await DarkAlertDialog.showMessage(
        context,
        title: 'Backup Berhasil Dibuat',
        message:
            'File cadangan .json telah dibuat dan siap disimpan ke memori HP atau Google Drive.',
        tone: AlertTone.success,
      );
      setState(() {});
    } catch (e) {
      if (!mounted) return;
      await DarkAlertDialog.showMessage(
        context,
        title: 'Gagal Ekspor Backup',
        message: e.toString(),
        tone: AlertTone.danger,
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _importBackup() async {
    final confirm = await DarkAlertDialog.showConfirm(
      context,
      title: 'Pulihkan Data dari File?',
      message:
          'Data stock dan transaksi saat ini akan diganti dengan isi file backup .json yang dipilih.',
      tone: AlertTone.warning,
      confirmLabel: 'Pilih File Backup',
    );
    if (!confirm || !mounted) return;

    setState(() => _busy = true);
    try {
      final restored =
          await ref.read(backupRestoreServiceProvider).importBackupFromFile();
      if (!mounted || !restored) return;
      final prefs = ref.read(preferencesServiceProvider);
      ref.read(dashboardSellRateProvider.notifier).state = prefs.sellRate;
      ref.read(profileNameProvider.notifier).state = prefs.profileName;
      ref.read(gamepassTaxEnabledProvider.notifier).state =
          prefs.isGamepassTaxEnabled;
      ref.invalidate(appAppearanceProvider);

      await DarkAlertDialog.showMessage(
        context,
        title: 'Data Berhasil Dipulihkan!',
        message:
            'Seluruh stock, investor, notifikasi, & riwayat transaksi dari file backup telah dimuat.',
        tone: AlertTone.success,
      );
    } catch (e) {
      if (!mounted) return;
      await DarkAlertDialog.showMessage(
        context,
        title: 'File Backup Tidak Valid',
        message: 'Pastikan memilih file .json hasil ekspor Jufa Store.',
        tone: AlertTone.danger,
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalRobux = ref.watch(totalActiveRobuxProvider);
    final salesCount = (ref.watch(allSalesProvider).valueOrNull ?? []).length;
    final prefs = ref.watch(preferencesServiceProvider);
    final autoSync = ref.watch(autoSyncEnabledProvider);
    final wifiOnly = ref.watch(wifiOnlySyncProvider);

    final parsedBackupDate =
        prefs.lastBackupIso.isEmpty
            ? null
            : DateTime.tryParse(prefs.lastBackupIso);
    final lastBackupLabel =
        parsedBackupDate == null
            ? 'Belum ada'
            : DateFormatter.shortDayMonth(parsedBackupDate);

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft, size: 20),
          onPressed: () => context.pop(),
        ),
        title: const Text('Backup, Restore & Sync'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
          children: [
            SurfaceCard(
              borderColor: AppColors.limeBorder,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Mode Offline-First',
                        style: AppTypography.cardHeading,
                      ),
                      MicroBadge(label: 'Lokal Aktif'),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Semua transaksi & stock tersimpan lokal di HP. Aplikasi tetap berjalan lancar tanpa koneksi internet.',
                    style: AppTypography.micro,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _MiniStat(
                          label: 'Stock Lokal',
                          value: CurrencyFormatter.robux(totalRobux),
                          color: AppColors.accentLime,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _MiniStat(
                          label: 'Transaksi',
                          value: '$salesCount Data',
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _MiniStat(
                          label: 'Last Backup',
                          value: lastBackupLabel,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            SurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Backup & Restore Lokal (File)',
                    style: AppTypography.cardHeading,
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Ekspor seluruh data stock & penjualan ke file .json agar aman saat ganti HP meski 100% offline.',
                    style: AppTypography.micro,
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 44,
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              backgroundColor: AppColors.badgeLimeBg,
                              foregroundColor: AppColors.accentLime,
                              side: BorderSide(color: AppColors.limeBorder),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: _busy ? null : _exportBackup,
                            child: Text(
                              'Ekspor Backup',
                              style: AppTypography.label.copyWith(
                                color: AppColors.accentLime,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: SizedBox(
                          height: 44,
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              backgroundColor: AppColors.bgInput,
                              foregroundColor: AppColors.textPrimary,
                              side: const BorderSide(
                                color: AppColors.borderSubtle,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: _busy ? null : _importBackup,
                            child: Text(
                              'Pulihkan File',
                              style: AppTypography.label.copyWith(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            SurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Sinkronisasi Online (Opsional)',
                    style: AppTypography.cardHeading,
                  ),
                  const SizedBox(height: 10),
                  _ToggleCardRow(
                    title: 'Auto-Sync saat Online',
                    subtitle: 'Otomatis unggah antrean data saat terhubung',
                    value: autoSync,
                    onChanged: (v) async {
                      await prefs.setAutoSyncEnabled(v);
                      ref.read(autoSyncEnabledProvider.notifier).state = v;
                    },
                  ),
                  const SizedBox(height: 8),
                  _ToggleCardRow(
                    title: 'Sinkron hanya via Wi-Fi',
                    subtitle: 'Hemat kuota data seluler',
                    value: wifiOnly,
                    onChanged: (v) async {
                      await prefs.setWifiOnlySync(v);
                      ref.read(wifiOnlySyncProvider.notifier).state = v;
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.label,
    required this.value,
    this.color = AppColors.textPrimary,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.bgInput,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTypography.micro),
          const SizedBox(height: 3),
          Text(
            value,
            style: AppTypography.label.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _ToggleCardRow extends StatelessWidget {
  const _ToggleCardRow({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.bgInput,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTypography.bodyMedium),
                Text(subtitle, style: AppTypography.micro),
              ],
            ),
          ),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}

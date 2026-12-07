import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/services/biometric_service.dart';
import '../../../../core/services/preferences_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_ext.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/dark_alert_dialog.dart';
import '../../../../core/widgets/micro_badge.dart';
import '../../../../core/widgets/surface_card.dart';
import '../../../app_update/presentation/controllers/app_update_controller.dart';
import '../../../dashboard/presentation/controllers/dashboard_controller.dart';
import '../../../onboarding/data/auth_repository.dart';
import '../../../onboarding/presentation/controllers/onboarding_controller.dart';
import '../controllers/settings_controller.dart';

class AppSettingsScreen extends ConsumerStatefulWidget {
  const AppSettingsScreen({super.key});

  @override
  ConsumerState<AppSettingsScreen> createState() => _AppSettingsScreenState();
}

class _AppSettingsScreenState extends ConsumerState<AppSettingsScreen> {
  late final TextEditingController _sellRateCtrl;
  late final TextEditingController _lowStockCtrl;

  @override
  void initState() {
    super.initState();
    final prefs = ref.read(preferencesServiceProvider);
    final rate = prefs.sellRate;
    _sellRateCtrl = TextEditingController(
      text:
          rate > 0
              ? (rate % 1 == 0
                  ? rate.toInt().toString()
                  : rate.toString())
              : '',
    );
    _lowStockCtrl = TextEditingController(
      text: prefs.lowStockThreshold.toString(),
    );
  }

  @override
  void dispose() {
    _sellRateCtrl.dispose();
    _lowStockCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveSellRate() async {
    final raw = _sellRateCtrl.text.trim();
    final parsed = raw.isEmpty ? 0.0 : CurrencyFormatter.parseDouble(raw);
    if (raw.isNotEmpty && parsed <= 0) {
      await DarkAlertDialog.showMessage(
        context,
        title: 'Rate Jual Tidak Valid',
        message: 'Masukkan angka rate jual yang lebih dari 0.',
        tone: AlertTone.warning,
      );
      return;
    }
    final thresholdRaw = _lowStockCtrl.text.trim();
    final threshold =
        thresholdRaw.isEmpty ? 0 : CurrencyFormatter.parseInt(thresholdRaw);

    final prefs = ref.read(preferencesServiceProvider);
    await prefs.setSellRate(parsed);
    await prefs.setLowStockThreshold(threshold < 0 ? 0 : threshold);
    ref.read(dashboardSellRateProvider.notifier).state = parsed;
    ref.read(lowStockThresholdProvider.notifier).state =
        threshold < 0 ? 0 : threshold;
    if (!mounted) return;
    await DarkAlertDialog.showMessage(
      context,
      title: 'Pengaturan Disimpan',
      message: 'Rate jual, batas stok menipis & pengaturan berhasil disimpan.',
      tone: AlertTone.success,
    );
  }

  Future<bool> _verifyCurrentPinDialog() async {
    final pinCtrl = TextEditingController();
    bool? verified;
    try {
      verified = await showDialog<bool>(
        context: context,
        builder: (ctx) {
          String? errText;
          return StatefulBuilder(
            builder: (ctx, setDialogState) {
              return AlertDialog(
                backgroundColor: ctx.surfaceCard,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                  side: BorderSide(color: ctx.subtleBorder),
                ),
                title: const Text(
                  'Verifikasi PIN Saat Ini',
                  style: AppTypography.cardHeading,
                ),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Masukkan PIN 6 digit untuk menonaktifkan kunci aplikasi.',
                      style: AppTypography.label,
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: pinCtrl,
                      keyboardType: TextInputType.number,
                      obscureText: true,
                      maxLength: 6,
                      autofocus: true,
                      style: AppTypography.bodyMedium,
                      decoration: InputDecoration(
                        hintText: '6 digit PIN',
                        counterText: '',
                        errorText: errText,
                      ),
                    ),
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(ctx).pop(false),
                    child: const Text('Batal'),
                  ),
                  TextButton(
                    onPressed: () async {
                      final ok = await ref
                          .read(authRepositoryProvider)
                          .verifyPin(pinCtrl.text.trim());
                      if (!ctx.mounted) return;
                      if (ok) {
                        Navigator.of(ctx).pop(true);
                      } else {
                        setDialogState(() => errText = 'PIN salah');
                      }
                    },
                    child: Text(
                      'Verifikasi',
                      style: TextStyle(color: ctx.accentText),
                    ),
                  ),
                ],
              );
            },
          );
        },
      );
    } finally {
      pinCtrl.dispose();
    }
    return verified == true;
  }

  @override
  Widget build(BuildContext context) {
    final prefs = ref.watch(preferencesServiceProvider);
    final autoSync = ref.watch(autoSyncEnabledProvider);
    final pinLock = ref.watch(pinLockEnabledProvider);
    final bioEnabled = ref.watch(biometricEnabledProvider);
    final webEnabled = ref.watch(webIntegrationEnabledProvider);
    final updateState = ref.watch(appUpdateControllerProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft, size: 20),
          onPressed: () => context.pop(),
        ),
        title: const Text('Settings'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: GestureDetector(
                onTap: _saveSellRate,
                child: const MicroBadge(label: 'Simpan'),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            // Card 1: Mode Offline & Backup Data
            SurfaceCard(
              borderColor: context.accentBorder,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Mode Offline & Backup Data',
                        style: AppTypography.cardHeading,
                      ),
                      MicroBadge(label: 'Siap Offline'),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _InfoRow(
                    label: 'Penyimpanan Utama',
                    value: 'Database Lokal HP',
                  ),
                  const SizedBox(height: 8),
                  _SwitchRow(
                    title: 'Auto-Sync saat Online',
                    subtitle: 'Sinkron otomatis ketika ada internet',
                    value: autoSync,
                    onChanged: (v) async {
                      await prefs.setAutoSyncEnabled(v);
                      ref.read(autoSyncEnabledProvider.notifier).state = v;
                    },
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        prefs.lastBackupIso.isEmpty
                            ? 'Belum pernah backup'
                            : 'Backup tersimpan',
                        style: AppTypography.micro,
                      ),
                      GestureDetector(
                        onTap: () async {
                          await context.push(AppRoutes.backupSync);
                          if (mounted) setState(() {});
                        },
                        child: Text(
                          'Kelola Backup & Restore →',
                          style: AppTypography.caption.copyWith(
                            color: context.accentText,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            // Card 2: Default Kalkulator & Keamanan (NO Rate Modal default!)
            SurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Default Kalkulator & Keamanan',
                    style: AppTypography.cardHeading,
                  ),
                  const SizedBox(height: 10),
                  const Text('Rate Jual / 1 Robux', style: AppTypography.label),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _sellRateCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    style: AppTypography.bodyMedium.copyWith(
                      color: context.accentText,
                      fontWeight: FontWeight.w700,
                    ),
                    decoration: const InputDecoration(
                      hintText: 'Belum diatur (Rp 0)',
                      prefixText: 'Rp ',
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Rate modal/beli otomatis mengikuti batch stock aktif saat tambah stock.',
                    style: AppTypography.micro,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Batas Peringatan Stok Menipis (R\$)',
                    style: AppTypography.label,
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _lowStockCtrl,
                    keyboardType: TextInputType.number,
                    style: AppTypography.bodyMedium,
                    decoration: const InputDecoration(
                      hintText: 'Contoh: 1000 (isi 0 untuk matikan)',
                      suffixText: 'R\$',
                    ),
                  ),
                  const SizedBox(height: 10),
                  _SwitchRow(
                    title: 'Kunci Aplikasi dengan PIN',
                    subtitle: 'Minta PIN 6 digit saat buka app',
                    value: pinLock,
                    onChanged: (v) async {
                      if (!v) {
                        final ok = await _verifyCurrentPinDialog();
                        if (!ok || !mounted) return;
                      }
                      await prefs.setPinLockEnabled(v);
                      ref.read(pinLockEnabledProvider.notifier).state = v;
                    },
                  ),
                  const SizedBox(height: 8),
                  _SwitchRow(
                    title: 'Buka Kunci Sidik Jari (Biometrik)',
                    subtitle: 'Login cepat pakai fingerprint / wajah HP',
                    value: bioEnabled,
                    onChanged: (v) async {
                      if (v) {
                        final avail =
                            await ref
                                .read(biometricServiceProvider)
                                .isAvailable();
                        if (!avail) {
                          if (!context.mounted) return;
                          await DarkAlertDialog.showMessage(
                            context,
                            title: 'Biometrik Tidak Tersedia',
                            message:
                                'Pastikan HP Anda memiliki sensor sidik jari/wajah dan sudah diaktifkan di Pengaturan Android.',
                            tone: AlertTone.warning,
                          );
                          return;
                        }
                        final authed = await ref
                            .read(biometricServiceProvider)
                            .authenticate(
                              reason:
                                  'Konfirmasi sidik jari untuk mengaktifkan buka kunci biometrik',
                            );
                        if (!authed) return;
                      }
                      await prefs.setBiometricEnabled(v);
                      ref.read(biometricEnabledProvider.notifier).state = v;
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            // Card 3: Integrasi Website (Opsional / Terpisah)
            SurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Integrasi Website',
                        style: AppTypography.cardHeading,
                      ),
                      MicroBadge(
                        label: 'Opsional',
                        tone: MicroBadgeTone.neutral,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _SwitchRow(
                    title: 'Hubungkan ke Website',
                    subtitle: 'Matikan jika pakai mode aplikasi saja',
                    value: webEnabled,
                    onChanged: (v) async {
                      await prefs.setWebIntegrationEnabled(v);
                      ref.read(webIntegrationEnabledProvider.notifier).state =
                          v;
                    },
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Sistem web & app terpisah',
                        style: AppTypography.micro,
                      ),
                      GestureDetector(
                        onTap: () => context.push(AppRoutes.webConnection),
                        child: Text(
                          'Atur Koneksi Web →',
                          style: AppTypography.caption.copyWith(
                            color: context.accentText,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            // Card 4: Keamanan & Sistem (dari Menu Lainnya sebelumnya)
            SurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Keamanan & Sistem',
                    style: AppTypography.cardHeading,
                  ),
                  const SizedBox(height: 10),
                  _ActionLinkRow(
                    label: 'Cek Pembaruan Aplikasi',
                    badge:
                        updateState.hasUpdate &&
                                updateState.latestRelease != null
                            ? updateState.latestRelease!.tagName
                            : 'v${updateState.installedVersion}',
                    badgeLime: updateState.hasUpdate,
                    onTap: () => context.push(AppRoutes.appUpdate),
                  ),
                  const SizedBox(height: 8),
                  _ActionLinkRow(
                    label: 'Ubah PIN Keamanan (6 Digit)',
                    onTap: () => context.push(AppRoutes.changePin),
                  ),
                  const SizedBox(height: 8),
                  _ActionLinkRow(
                    label: 'Kunci Aplikasi Sekarang',
                    onTap: () {
                      ref.read(sessionLockedProvider.notifier).lock();
                      context.go(AppRoutes.pinLock);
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

class _ActionLinkRow extends StatelessWidget {
  const _ActionLinkRow({
    required this.label,
    required this.onTap,
    this.badge,
    this.badgeLime = false,
  });

  final String label;
  final VoidCallback onTap;
  final String? badge;
  final bool badgeLime;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        decoration: BoxDecoration(
          color: context.surfaceInput,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Expanded(child: Text(label, style: AppTypography.bodyMedium)),
            if (badge != null) ...[
              MicroBadge(
                label: badge!,
                tone: badgeLime ? MicroBadgeTone.lime : MicroBadgeTone.neutral,
              ),
              const SizedBox(width: 8),
            ],
            const Icon(
              LucideIcons.chevronRight,
              size: 15,
              color: AppColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: context.surfaceInput,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTypography.label),
          Text(
            value,
            style: AppTypography.label.copyWith(
              color: context.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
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
        color: context.surfaceInput,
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

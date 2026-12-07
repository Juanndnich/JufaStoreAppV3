import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../../../../core/services/preferences_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_ext.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_controller.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/ui_feedback.dart';
import '../../../../core/widgets/dark_alert_dialog.dart';
import '../../../../core/widgets/micro_badge.dart';
import '../../../../core/widgets/primary_lime_button.dart';
import '../../../../core/widgets/surface_card.dart';
import '../../../investors/presentation/controllers/investor_controller.dart';
import '../../../onboarding/presentation/controllers/onboarding_controller.dart';
import '../../../sales/presentation/controllers/sales_controller.dart';
import '../../../stock/presentation/controllers/stock_controller.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _storeCtrl;
  late final TextEditingController _waCtrl;
  late final TextEditingController _bioCtrl;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final prefs = ref.read(preferencesServiceProvider);
    _nameCtrl = TextEditingController(text: prefs.profileName);
    _storeCtrl = TextEditingController(text: prefs.storeName);
    _waCtrl = TextEditingController(text: prefs.adminWhatsapp);
    _bioCtrl = TextEditingController(text: prefs.profileBio);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _storeCtrl.dispose();
    _waCtrl.dispose();
    _bioCtrl.dispose();
    super.dispose();
  }

  Future<void> _deleteManagedFile(String path) async {
    if (path.trim().isEmpty) return;
    try {
      final f = File(path);
      if (await f.exists()) {
        await f.delete();
      }
    } catch (_) {}
  }

  Future<void> _pickAvatarPhoto() async {
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['png', 'jpg', 'jpeg', 'webp', 'gif'],
      );
      if (files.isEmpty) return;
      final srcPath = files.first.path;
      if (srcPath == null) return;

      final oldPath = ref.read(appAppearanceProvider).avatarPath;
      final appDir = await getApplicationDocumentsDirectory();
      final ext = p.extension(srcPath);
      final destFile = File(
        p.join(
          appDir.path,
          'profile_avatar_${DateTime.now().millisecondsSinceEpoch}$ext',
        ),
      );
      await File(srcPath).copy(destFile.path);
      await ref
          .read(appAppearanceProvider.notifier)
          .setAvatarPath(destFile.path);
      if (oldPath != destFile.path) {
        await _deleteManagedFile(oldPath);
      }

      if (!mounted) return;
      await DarkAlertDialog.showMessage(
        context,
        title: 'Foto Profil Diperbarui!',
        message: 'Foto ${p.basename(srcPath)} berhasil dipasang sebagai avatar.',
        tone: AlertTone.success,
      );
    } catch (e) {
      if (!mounted) return;
      await DarkAlertDialog.showMessage(
        context,
        title: 'Gagal Memasang Foto',
        message: 'Tidak dapat memuat file foto yang dipilih: $e',
        tone: AlertTone.danger,
      );
    }
  }

  Future<void> _removeAvatarPhoto() async {
    final oldPath = ref.read(appAppearanceProvider).avatarPath;
    await ref.read(appAppearanceProvider.notifier).setAvatarPath('');
    await _deleteManagedFile(oldPath);
  }

  Future<void> _pickBannerMedia() async {
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['mp4', 'gif', 'webp', 'png', 'jpg', 'jpeg'],
      );
      if (files.isEmpty) return;
      final srcPath = files.first.path;
      if (srcPath == null) return;

      final oldPath = ref.read(appAppearanceProvider).bannerPath;
      // Copy into app documents dir so banner persists across cache clears
      final appDir = await getApplicationDocumentsDirectory();
      final ext = p.extension(srcPath);
      final destFile = File(
        p.join(
          appDir.path,
          'profile_banner_${DateTime.now().millisecondsSinceEpoch}$ext',
        ),
      );
      await File(srcPath).copy(destFile.path);
      await ref
          .read(appAppearanceProvider.notifier)
          .setBannerPath(destFile.path);
      if (oldPath != destFile.path) {
        await _deleteManagedFile(oldPath);
      }

      if (!mounted) return;
      await DarkAlertDialog.showMessage(
        context,
        title: 'Banner Diperbarui!',
        message:
            'Media ${p.basename(srcPath)} aktif sebagai banner menyatu di background aplikasi.',
        tone: AlertTone.success,
      );
    } catch (e) {
      if (!mounted) return;
      await DarkAlertDialog.showMessage(
        context,
        title: 'Gagal Memasang Banner',
        message: 'Tidak dapat memuat media banner yang dipilih: $e',
        tone: AlertTone.danger,
      );
    }
  }

  Future<void> _removeBannerMedia() async {
    final oldPath = ref.read(appAppearanceProvider).bannerPath;
    await ref.read(appAppearanceProvider.notifier).setBannerPath('');
    await _deleteManagedFile(oldPath);
  }

  Future<void> _saveProfile() async {
    final name = _nameCtrl.text.trim();
    final store = _storeCtrl.text.trim();
    if (name.isEmpty || store.isEmpty) {
      await DarkAlertDialog.showMessage(
        context,
        title: 'Nama Wajib Diisi',
        message: 'Isi Nama Tampilan dan Nama Toko terlebih dahulu.',
        tone: AlertTone.warning,
      );
      return;
    }

    setState(() => _saving = true);
    try {
      final prefs = ref.read(preferencesServiceProvider);
      await prefs.setProfileName(name);
      await prefs.setStoreName(store);
      await prefs.setAdminWhatsapp(_waCtrl.text);
      await prefs.setProfileBio(_bioCtrl.text);
      ref.read(profileNameProvider.notifier).state = name;
      if (!mounted) return;
      setState(() => _saving = false);
      await DarkAlertDialog.showMessage(
        context,
        title: 'Profil Disimpan',
        message: 'Identitas toko & kasir berhasil diperbarui.',
        tone: AlertTone.success,
      );
    } catch (e) {
      if (!mounted) return;
      await DarkAlertDialog.showMessage(
        context,
        title: 'Gagal Menyimpan Profil',
        message: 'Terjadi kesalahan saat menyimpan profil: $e',
        tone: AlertTone.danger,
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final appearance = ref.watch(appAppearanceProvider);
    final totalRobux = ref.watch(totalActiveRobuxProvider);
    final salesCount = (ref.watch(allSalesProvider).valueOrNull ?? []).length;
    final investorCount = ref.watch(activeInvestorsCountProvider);

    final displayName =
        _nameCtrl.text.trim().isEmpty ? 'Jufa Admin' : _nameCtrl.text.trim();
    final initial = displayName[0].toUpperCase();
    final bannerFileName =
        appearance.hasBannerFile
            ? p.basename(appearance.bannerPath)
            : 'Belum ada banner';

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: ListView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            // Top floating action row over the seamless global banner
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: () {
                    UiFeedback.click();
                    context.pop();
                  },
                  child: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: context.surfaceCard.withValues(alpha: 0.78),
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Icon(
                      LucideIcons.arrowLeft,
                      size: 18,
                      color: context.textPrimary,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    UiFeedback.click();
                    _pickBannerMedia();
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: context.surfaceCard.withValues(alpha: 0.82),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: context.accentBorder),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          LucideIcons.video,
                          size: 14,
                          color: context.accentText,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Ganti Banner',
                          style: AppTypography.micro.copyWith(
                            color: context.accentText,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 54),
            // Discord-style Avatar + Edit Photo Pill + Role Badge
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    GestureDetector(
                      onTap: () {
                        UiFeedback.click();
                        _pickAvatarPhoto();
                      },
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              color: context.surfaceCard,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: context.accent,
                                width: 2,
                              ),
                            ),
                            clipBehavior: Clip.antiAlias,
                            alignment: Alignment.center,
                            child:
                                appearance.hasAvatarPhoto
                                    ? Image.file(
                                      File(appearance.avatarPath),
                                      width: 80,
                                      height: 80,
                                      fit: BoxFit.cover,
                                      errorBuilder:
                                          (_, _, _) => Text(
                                            initial,
                                            style: AppTypography.display
                                                .copyWith(
                                                  color: context.accentText,
                                                  fontSize: 30,
                                                ),
                                          ),
                                    )
                                    : Text(
                                      initial,
                                      style: AppTypography.display.copyWith(
                                        color: context.accentText,
                                        fontSize: 30,
                                      ),
                                    ),
                          ),
                          Positioned(
                            right: -2,
                            bottom: -2,
                            child: Container(
                              width: 26,
                              height: 26,
                              decoration: BoxDecoration(
                                color:
                                    context.isGradientTheme
                                        ? null
                                        : context.accent,
                                gradient:
                                    context.isGradientTheme
                                        ? context.accentGradient
                                        : null,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color:
                                      Theme.of(context).scaffoldBackgroundColor,
                                  width: 2,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Icon(
                                LucideIcons.pencil,
                                size: 12,
                                color: context.onAccent,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    GestureDetector(
                      onTap: () {
                        UiFeedback.click();
                        _pickAvatarPhoto();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: context.surfaceCard.withValues(alpha: 0.92),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: context.accentBorder),
                        ),
                        child: Text(
                          'Ubah Foto',
                          style: AppTypography.micro.copyWith(
                            color: context.accentText,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                MicroBadge(
                  label:
                      'Owner  |  ${_storeCtrl.text.trim().isEmpty ? 'Jufa Store' : _storeCtrl.text.trim()}',
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(displayName, style: AppTypography.pageTitle),
            const SizedBox(height: 2),
            Text(
              _bioCtrl.text.trim().isEmpty
                  ? 'Kasir & Pemilik Toko'
                  : _bioCtrl.text.trim(),
              style: AppTypography.label,
            ),
            const SizedBox(height: 14),
            // 3 Mini Stats
            Row(
              children: [
                Expanded(
                  child: _ProfileStat(label: 'Transaksi', value: '$salesCount'),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _ProfileStat(
                    label: 'Stock Aktif',
                    value: CurrencyFormatter.robux(totalRobux),
                    highlight: true,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _ProfileStat(
                    label: 'Investor',
                    value: '$investorCount Orang',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            // Banner Media Card (MP4 / GIF / WEBP / PNG / JPG)
            SurfaceCard(
              borderColor: context.accentBorder,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Media Profil & Banner',
                        style: AppTypography.cardHeading,
                      ),
                      MicroBadge(label: 'MP4 / GIF / IMG'),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: context.surfaceInput,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Foto Profil',
                                style: AppTypography.label.copyWith(
                                  color: context.textPrimary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                appearance.hasAvatarPhoto
                                    ? p.basename(appearance.avatarPath)
                                    : 'Belum ada foto (pakai inisial)',
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.micro,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: _pickAvatarPhoto,
                          child: Text(
                            'Pilih Foto',
                            style: AppTypography.caption.copyWith(
                              color: context.accentText,
                            ),
                          ),
                        ),
                        if (appearance.hasAvatarPhoto) ...[
                          const SizedBox(width: 10),
                          GestureDetector(
                            onTap: _removeAvatarPhoto,
                            child: Text(
                              'Hapus',
                              style: AppTypography.caption.copyWith(
                                color: AppColors.dangerText,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: context.surfaceInput,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            bannerFileName,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.label.copyWith(
                              color: context.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: _pickBannerMedia,
                          child: Text(
                            'Pilih File',
                            style: AppTypography.caption.copyWith(
                              color: context.accentText,
                            ),
                          ),
                        ),
                        if (appearance.hasBannerFile) ...[
                          const SizedBox(width: 10),
                          GestureDetector(
                            onTap: _removeBannerMedia,
                            child: Text(
                              'Hapus',
                              style: AppTypography.caption.copyWith(
                                color: AppColors.dangerText,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: context.surfaceInput,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Expanded(
                          child: Text(
                            'Menyatu di Semua Halaman (Loop)',
                            style: AppTypography.label,
                          ),
                        ),
                        Switch(
                          value: appearance.bannerGlobalEnabled,
                          onChanged:
                              (v) => ref
                                  .read(appAppearanceProvider.notifier)
                                  .setBannerGlobalEnabled(v),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            // Edit Identity Form
            SurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Edit Identitas Profil',
                    style: AppTypography.cardHeading,
                  ),
                  const SizedBox(height: 12),
                  const Text('Nama Tampilan *', style: AppTypography.label),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _nameCtrl,
                    onChanged: (_) => setState(() {}),
                    style: AppTypography.bodyMedium,
                    decoration: const InputDecoration(hintText: 'Jufa Admin'),
                  ),
                  const SizedBox(height: 12),
                  const Text('Nama Toko *', style: AppTypography.label),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _storeCtrl,
                    onChanged: (_) => setState(() {}),
                    style: AppTypography.bodyMedium,
                    decoration: const InputDecoration(hintText: 'Jufa Store'),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Nomor WhatsApp Admin (Opsional)',
                    style: AppTypography.label,
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _waCtrl,
                    keyboardType: TextInputType.phone,
                    style: AppTypography.bodyMedium,
                    decoration: const InputDecoration(hintText: '0812xxxxxxxx'),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Bio / Deskripsi Singkat',
                    style: AppTypography.label,
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _bioCtrl,
                    onChanged: (_) => setState(() {}),
                    style: AppTypography.bodyMedium,
                    decoration: const InputDecoration(
                      hintText: 'Contoh: Top-up Robux & App Premium 24/7',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            PrimaryLimeButton(
              label: 'Simpan Perubahan Profil',
              isLoading: _saving,
              onPressed: _saveProfile,
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileStat extends StatelessWidget {
  const _ProfileStat({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      borderRadius: 12,
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTypography.micro),
          const SizedBox(height: 2),
          Text(
            value,
            style: AppTypography.label.copyWith(
              color: highlight ? context.accentText : context.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

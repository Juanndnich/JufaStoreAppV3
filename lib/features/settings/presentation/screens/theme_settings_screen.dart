import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_controller.dart';
import '../../../../core/widgets/dark_alert_dialog.dart';
import '../../../../core/widgets/micro_badge.dart';
import '../../../../core/widgets/primary_lime_button.dart';
import '../../../../core/widgets/surface_card.dart';

class ThemeSettingsScreen extends ConsumerStatefulWidget {
  const ThemeSettingsScreen({super.key});

  @override
  ConsumerState<ThemeSettingsScreen> createState() =>
      _ThemeSettingsScreenState();
}

class _ThemeSettingsScreenState extends ConsumerState<ThemeSettingsScreen> {
  late final TextEditingController _hex1Ctrl;
  late final TextEditingController _hex2Ctrl;

  static const _presets = [
    '#B4F053',
    '#38BDF8',
    '#A78BFA',
    '#FB7185',
    '#FBBF24',
  ];

  @override
  void initState() {
    super.initState();
    final state = ref.read(appAppearanceProvider);
    _hex1Ctrl = TextEditingController(text: state.accentHex1);
    _hex2Ctrl = TextEditingController(text: state.accentHex2);
  }

  @override
  void dispose() {
    _hex1Ctrl.dispose();
    _hex2Ctrl.dispose();
    super.dispose();
  }

  Future<void> _applyCustomHex() async {
    final c1 = tryParseHexColor(_hex1Ctrl.text);
    final c2 = tryParseHexColor(_hex2Ctrl.text);
    if (c1 == null || c2 == null) {
      await DarkAlertDialog.showMessage(
        context,
        title: 'Format HEX Tidak Valid',
        message: 'Gunakan format 6 digit HEX seperti #B4F053 dan #38BDF8.',
        tone: AlertTone.warning,
      );
      return;
    }

    final ctrl = ref.read(appAppearanceProvider.notifier);
    await ctrl.setAccentHex1(_hex1Ctrl.text);
    await ctrl.setAccentHex2(_hex2Ctrl.text);

    if (!mounted) return;
    await DarkAlertDialog.showMessage(
      context,
      title: 'Tema Diterapkan!',
      message: 'Warna aksen & gradasi kustom berhasil disimpan.',
      tone: AlertTone.success,
    );
  }

  @override
  Widget build(BuildContext context) {
    final appearance = ref.watch(appAppearanceProvider);
    final ctrl = ref.read(appAppearanceProvider.notifier);

    final previewC1 =
        tryParseHexColor(_hex1Ctrl.text) ?? appearance.accentColor1;
    final previewC2 =
        tryParseHexColor(_hex2Ctrl.text) ?? appearance.accentColor2;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft, size: 20),
          onPressed: () => context.pop(),
        ),
        title: const Text('Tampilan & Tema'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            // Card 1: Mode Tampilan (Ikuti HP | Gelap | Terang)
            SurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Mode Tampilan', style: AppTypography.cardHeading),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: AppColors.bgInput,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        _ModePill(
                          label: 'Ikuti HP',
                          selected: appearance.themeModeKey == 'system',
                          onTap: () => ctrl.setThemeModeKey('system'),
                        ),
                        _ModePill(
                          label: 'Gelap',
                          selected: appearance.themeModeKey == 'dark',
                          onTap: () => ctrl.setThemeModeKey('dark'),
                        ),
                        _ModePill(
                          label: 'Terang',
                          selected: appearance.themeModeKey == 'light',
                          onTap: () => ctrl.setThemeModeKey('light'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Mode "Ikuti HP" otomatis menyesuaikan tampilan terang atau gelap perangkat Android.',
                    style: AppTypography.micro,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            // Card 2: Warna Aksen & Gradasi Custom (dengan Input HEX!)
            SurfaceCard(
              borderColor: AppColors.limeBorder,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Warna Aksen & Gradasi',
                        style: AppTypography.cardHeading,
                      ),
                      MicroBadge(label: 'Custom HEX'),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children:
                        _presets.map((hex) {
                          final col = tryParseHexColor(hex)!;
                          final active =
                              appearance.accentHex1.toUpperCase() == hex;
                          return GestureDetector(
                            onTap: () {
                              _hex1Ctrl.text = hex;
                              ctrl.setAccentHex1(hex);
                              setState(() {});
                            },
                            child: AnimatedContainer(
                              duration: AppMotion.microPress,
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color:
                                      active
                                          ? AppColors.textPrimary
                                          : Colors.transparent,
                                  width: 2,
                                ),
                              ),
                              padding: const EdgeInsets.all(4),
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: col,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.bgInput,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Expanded(
                          child: Text(
                            'Aktifkan Tema Gradasi (2 Warna)',
                            style: AppTypography.bodyMedium,
                          ),
                        ),
                        Switch(
                          value: appearance.gradientEnabled,
                          onChanged: ctrl.setGradientEnabled,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Kode HEX 1',
                              style: AppTypography.micro,
                            ),
                            const SizedBox(height: 4),
                            TextField(
                              controller: _hex1Ctrl,
                              onChanged: (_) => setState(() {}),
                              style: AppTypography.label.copyWith(
                                color: AppColors.textPrimary,
                              ),
                              decoration: InputDecoration(
                                hintText: '#B4F053',
                                prefixIcon: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: CircleAvatar(
                                    radius: 7,
                                    backgroundColor: previewC1,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Kode HEX 2',
                              style: AppTypography.micro,
                            ),
                            const SizedBox(height: 4),
                            TextField(
                              controller: _hex2Ctrl,
                              onChanged: (_) => setState(() {}),
                              style: AppTypography.label.copyWith(
                                color: AppColors.textPrimary,
                              ),
                              decoration: InputDecoration(
                                hintText: '#38BDF8',
                                prefixIcon: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: CircleAvatar(
                                    radius: 7,
                                    backgroundColor: previewC2,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    height: 42,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: appearance.gradientEnabled ? null : previewC1,
                      gradient:
                          appearance.gradientEnabled
                              ? LinearGradient(colors: [previewC1, previewC2])
                              : null,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      appearance.gradientEnabled
                          ? 'Preview: ${_hex1Ctrl.text.trim().toUpperCase()} → ${_hex2Ctrl.text.trim().toUpperCase()}'
                          : 'Preview Warna: ${_hex1Ctrl.text.trim().toUpperCase()}',
                      style: AppTypography.caption.copyWith(
                        color:
                            previewC1.computeLuminance() > 0.45
                                ? AppColors.textOnLime
                                : Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            // Card 3: Seamless Global Banner Controls
            SurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Banner Latar Global (Seamless)',
                    style: AppTypography.cardHeading,
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.bgInput,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Expanded(
                          child: Text(
                            'Menyatu di Semua Halaman',
                            style: AppTypography.bodyMedium,
                          ),
                        ),
                        Switch(
                          value: appearance.bannerGlobalEnabled,
                          onChanged: ctrl.setBannerGlobalEnabled,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Expanded(
                        child: Text(
                          'Kegelapan Overlay (Agar Teks Jelas)',
                          style: AppTypography.micro,
                        ),
                      ),
                      Text(
                        '${(appearance.bannerOverlayOpacity.clamp(0.2, 0.9) * 100).round()}%',
                        style: AppTypography.caption.copyWith(
                          color: appearance.accentColor1,
                        ),
                      ),
                    ],
                  ),
                  Slider(
                    value: appearance.bannerOverlayOpacity.clamp(0.2, 0.9),
                    min: 0.2,
                    max: 0.9,
                    activeColor: appearance.accentColor1,
                    onChanged: ctrl.setBannerOverlayOpacity,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            PrimaryLimeButton(
              label: 'Terapkan Tampilan & Tema',
              onPressed: _applyCustomHex,
            ),
          ],
        ),
      ),
    );
  }
}

class _ModePill extends StatelessWidget {
  const _ModePill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    final fg =
        accent.computeLuminance() > 0.45 ? AppColors.textOnLime : Colors.white;
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: AppMotion.microPress,
          height: 36,
          decoration: BoxDecoration(
            color: selected ? accent : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: AppTypography.micro.copyWith(
              color: selected ? fg : AppColors.textSecondary,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_theme_ext.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/ui_feedback.dart';
import '../../../../core/widgets/micro_badge.dart';
import '../../../../core/widgets/surface_card.dart';
import '../controllers/stock_controller.dart';
import '../widgets/personal_usage_form_card.dart';
import '../widgets/stock_batch_card.dart';

class StockMainScreen extends ConsumerStatefulWidget {
  const StockMainScreen({super.key});

  @override
  ConsumerState<StockMainScreen> createState() => _StockMainScreenState();
}

class _StockMainScreenState extends ConsumerState<StockMainScreen> {
  int _selectedTab = 0; // 0: Stock, 1: Riwayat, 2: Penggunaan
  bool _showUsageForm = true;

  @override
  Widget build(BuildContext context) {
    final activeBatches =
        ref.watch(activeStockBatchesProvider).valueOrNull ?? [];
    final completedBatches =
        ref.watch(completedStockBatchesProvider).valueOrNull ?? [];
    final usages = ref.watch(personalUsagesProvider).valueOrNull ?? [];
    final totalRobux = ref.watch(totalActiveRobuxProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Stock', style: AppTypography.pageTitle),
                  GestureDetector(
                    onTap: () {
                      UiFeedback.click();
                      if (_selectedTab == 2) {
                        setState(() => _showUsageForm = !_showUsageForm);
                      } else {
                        context.push(AppRoutes.addStock);
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: context.accentFillDecoration(
                        borderRadius: 20,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            LucideIcons.plus,
                            size: 15,
                            color: context.onAccent,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            _selectedTab == 2 ? 'Catat' : 'Tambah',
                            style: AppTypography.label.copyWith(
                              color: context.onAccent,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // 3 Segmented Tabs
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: context.surfaceCard,
                  borderRadius: BorderRadius.circular(22),
                  border:
                      context.isLightMode
                          ? Border.all(color: context.subtleBorder)
                          : null,
                ),
                child: Row(
                  children: [
                    _SegmentTab(
                      label: 'Stock',
                      selected: _selectedTab == 0,
                      onTap: () {
                        UiFeedback.softClick();
                        setState(() => _selectedTab = 0);
                      },
                    ),
                    _SegmentTab(
                      label: 'Riwayat',
                      selected: _selectedTab == 1,
                      onTap: () {
                        UiFeedback.softClick();
                        setState(() => _selectedTab = 1);
                      },
                    ),
                    _SegmentTab(
                      label: 'Penggunaan',
                      selected: _selectedTab == 2,
                      onTap: () {
                        UiFeedback.softClick();
                        setState(() => _selectedTab = 2);
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Expanded(
              child: AnimatedSwitcher(
                duration: AppMotion.pageTransition,
                child: switch (_selectedTab) {
                  0 => ListView(
                    key: const ValueKey('tab_stock'),
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                    children: [
                      SurfaceCard(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Total Stock Robux Aktif',
                                    style: AppTypography.label,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    CurrencyFormatter.robux(totalRobux),
                                    style: AppTypography.display.copyWith(
                                      color: context.accentText,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            MicroBadge(
                              label: '${activeBatches.length} Batch Aktif',
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      if (activeBatches.isEmpty)
                        _EmptyStateCard(
                          icon: LucideIcons.box,
                          title: 'Belum Ada Stock Robux',
                          subtitle:
                              'Tekan tombol "+ Tambah" di kanan atas untuk mencatat pembelian stock atau sisa Robux.',
                        )
                      else
                        ...activeBatches.asMap().entries.map((entry) {
                          final idx = entry.key;
                          final batch = entry.value;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: StockBatchCard(
                                  batch: batch,
                                  onTap:
                                      () => context.push(
                                        '${AppRoutes.stockDetail}/${batch.id}',
                                      ),
                                )
                                .animate(delay: AppMotion.cardStagger * idx)
                                .fadeIn(duration: AppMotion.cardEntrance)
                                .slideY(begin: 0.06, end: 0),
                          );
                        }),
                    ],
                  ),
                  1 => ListView(
                    key: const ValueKey('tab_riwayat'),
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                    children: [
                      const Text(
                        'Riwayat Stock Habis & Selesai',
                        style: AppTypography.cardHeading,
                      ),
                      const SizedBox(height: 12),
                      if (completedBatches.isEmpty)
                        const _EmptyStateCard(
                          icon: LucideIcons.history,
                          title: 'Belum Ada Riwayat Stock Habis',
                          subtitle:
                              'Batch stock yang sudah habis terjual semua akan otomatis masuk ke sini.',
                        )
                      else
                        ...completedBatches.map((b) {
                          final soldCost = (b.soldRobux * b.buyRate).round();
                          final profit = b.revenueGenerated - soldCost;
                          final hasUnpaidLoan = !b.isLoanPaid && b.loanAmount > 0;
                          final statusLabel =
                              hasUnpaidLoan
                                  ? 'Belum Lunas'
                                  : b.soldRobux == 0 && b.personalUsedRobux > 0
                                  ? 'Dipakai Pribadi'
                                  : 'Habis Terjual';
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: SurfaceCard(
                              borderColor:
                                  hasUnpaidLoan
                                      ? AppColors.warningBorder
                                      : null,
                              onTap:
                                  () => context.push(
                                    '${AppRoutes.stockDetail}/${b.id}',
                                  ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          '${b.sourceName} (${CurrencyFormatter.robux(b.initialRobux)})',
                                          style: AppTypography.cardHeading,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      MicroBadge(
                                        label: statusLabel,
                                        tone:
                                            hasUnpaidLoan
                                                ? MicroBadgeTone.warning
                                                : MicroBadgeTone.neutral,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    DateFormatter.shortDate(b.purchaseDate),
                                    style: AppTypography.micro,
                                  ),
                                  const SizedBox(height: 10),
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: context.surfaceInput,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: _MiniMetric(
                                            label: 'Modal',
                                            value: CurrencyFormatter.rupiah(
                                              b.totalCost,
                                            ),
                                          ),
                                        ),
                                        Expanded(
                                          child: _MiniMetric(
                                            label: 'Omzet',
                                            value: CurrencyFormatter.rupiah(
                                              b.revenueGenerated,
                                            ),
                                          ),
                                        ),
                                        Expanded(
                                          child: _MiniMetric(
                                            label: 'Profit',
                                            value: CurrencyFormatter.rupiah(
                                              profit,
                                              showPlus: true,
                                            ),
                                            color:
                                                profit >= 0
                                                    ? context.accentText
                                                    : AppColors.dangerText,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                    ],
                  ),
                  _ => ListView(
                    key: const ValueKey('tab_penggunaan'),
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                    children: [
                      if (_showUsageForm) ...[
                        const PersonalUsageFormCard(),
                        const SizedBox(height: 16),
                      ],
                      const Text(
                        'Riwayat Penggunaan Pribadi',
                        style: AppTypography.cardHeading,
                      ),
                      const SizedBox(height: 10),
                      if (usages.isEmpty)
                        const _EmptyStateCard(
                          icon: LucideIcons.userCheck,
                          title: 'Belum Ada Penggunaan Pribadi',
                          subtitle:
                              'Penggunaan Robux sendiri akan memotong stock aktif secara FIFO dan tercatat di sini.',
                        )
                      else
                        ...usages.map(
                          (u) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: SurfaceCard(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          u.purpose,
                                          style: AppTypography.bodyMedium,
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          DateFormatter.shortDate(u.usageDate),
                                          style: AppTypography.micro,
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    CurrencyFormatter.robux(
                                      u.robuxAmount,
                                      showMinus: true,
                                    ),
                                    style: AppTypography.bodyMedium.copyWith(
                                      color: AppColors.textSecondary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SegmentTab extends StatelessWidget {
  const _SegmentTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: AppMotion.microPress,
          height: 36,
          decoration:
              selected
                  ? context.accentFillDecoration(borderRadius: 18)
                  : BoxDecoration(borderRadius: BorderRadius.circular(18)),
          alignment: Alignment.center,
          child: Text(
            label,
            style: AppTypography.label.copyWith(
              color: selected ? context.onAccent : context.textSecondary,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

class _MiniMetric extends StatelessWidget {
  const _MiniMetric({required this.label, required this.value, this.color});

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTypography.micro),
        const SizedBox(height: 2),
        Text(
          value,
          style: AppTypography.label.copyWith(
            color: color ?? context.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _EmptyStateCard extends StatelessWidget {
  const _EmptyStateCard({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      child: Column(
        children: [
          Icon(icon, size: 32, color: AppColors.textMuted),
          const SizedBox(height: 10),
          Text(title, style: AppTypography.cardHeading),
          const SizedBox(height: 4),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: AppTypography.label,
          ),
        ],
      ),
    );
  }
}

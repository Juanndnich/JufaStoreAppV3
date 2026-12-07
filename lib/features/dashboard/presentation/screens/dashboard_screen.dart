import 'dart:io';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/services/preferences_service.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_theme_ext.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_controller.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/ui_feedback.dart';
import '../../../../core/widgets/primary_lime_button.dart';
import '../../../../core/widgets/surface_card.dart';
import '../../../app_update/background/update_check_worker.dart';
import '../../../notifications/data/smart_reminder_service.dart';
import '../../../notifications/presentation/controllers/notification_controller.dart';
import '../../../onboarding/presentation/controllers/onboarding_controller.dart';
import '../../../sales/presentation/controllers/sales_controller.dart';
import '../../../settings/presentation/controllers/settings_controller.dart';
import '../../../stock/presentation/controllers/stock_controller.dart';
import '../../../web_orders/presentation/controllers/web_orders_controller.dart';
import '../controllers/dashboard_controller.dart';
import '../widgets/loan_reminder_card.dart';
import '../widgets/profit_line_chart_card.dart';
import '../widgets/sales_trend_chart_card.dart';
import '../widgets/selling_rate_card.dart';
import '../widgets/stock_summary_card.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  Future<void> _showEditRateSheet(BuildContext context, WidgetRef ref) async {
    final current = ref.read(dashboardSellRateProvider);
    final ctrl = TextEditingController(
      text: current > 0 ? CurrencyFormatter.rateNumber(current) : '',
    );

    try {
      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        backgroundColor: context.surfaceCard,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        builder: (ctx) {
          return Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              18,
              20,
              24 + MediaQuery.viewInsetsOf(ctx).bottom,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Atur Rate Jual / 1 Robux',
                  style: AppTypography.cardHeading,
                ),
                const SizedBox(height: 6),
                const Text(
                  'Digunakan untuk menghitung harga jual otomatis di Catat Penjualan & Kalkulator.',
                  style: AppTypography.micro,
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: ctrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  autofocus: true,
                  style: AppTypography.bodyMedium,
                  decoration: const InputDecoration(
                    hintText: 'Contoh: 140',
                    prefixText: 'Rp ',
                  ),
                ),
                const SizedBox(height: 16),
                PrimaryLimeButton(
                  label: 'Simpan Rate Jual',
                  onPressed: () async {
                    final raw = ctrl.text.trim();
                    final parsed =
                        raw.isEmpty ? 0.0 : CurrencyFormatter.parseDouble(raw);
                    if (raw.isNotEmpty && parsed <= 0) return;
                    await ref
                        .read(preferencesServiceProvider)
                        .setSellRate(parsed);
                    if (!ctx.mounted) return;
                    ref.read(dashboardSellRateProvider.notifier).state = parsed;
                    Navigator.of(ctx).pop();
                  },
                ),
              ],
            ),
          );
        },
      );
    } finally {
      ctrl.dispose();
    }
  }

  Future<void> _pickTrendDate(BuildContext context, WidgetRef ref) async {
    final current = ref.read(dashboardTrendFilterProvider);
    final picked = await showDatePicker(
      context: context,
      initialDate: current.date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      ref.read(dashboardTrendFilterProvider.notifier).state = TrendFilter(
        date: picked,
        isMonthly: current.isMonthly,
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileName = ref.watch(profileNameProvider);
    final totalRobux = ref.watch(totalActiveRobuxProvider);
    final todayOmzet = ref.watch(todayOmzetProvider);
    final todayProfit = ref.watch(todayProfitProvider);
    final sellRate = ref.watch(dashboardSellRateProvider);
    final unpaidLoans = ref.watch(unpaidLoanBatchesProvider);
    final trendFilter = ref.watch(dashboardTrendFilterProvider);
    final trendPoints = ref.watch(dashboardTrendDataProvider);
    final trendTotal = ref.watch(dashboardTrendTotalProvider);
    final allSales = ref.watch(allSalesProvider).valueOrNull ?? [];
    final webEnabled = ref.watch(webIntegrationEnabledProvider);
    final pendingOrders = ref.watch(pendingWebOrdersProvider);
    final unpaidSales = ref.watch(unpaidSalesProvider);
    final totalReceivables = ref.watch(totalUnpaidReceivablesProvider);
    final expiringSubs = ref.watch(expiringSoonSubscriptionsProvider);
    final appearance = ref.watch(appAppearanceProvider);
    final unreadNotifs = ref.watch(unreadNotificationCountProvider);

    final initial = profileName.isNotEmpty ? profileName[0].toUpperCase() : 'J';
    final hasAvatar = appearance.hasAvatarPhoto;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: RefreshIndicator(
          color: context.accent,
          backgroundColor: context.surfaceCard,
          onRefresh: () async {
            await ref.read(smartReminderServiceProvider).checkDailyReminders();
            await UpdateCheckWorker.checkSilentlyAndNotify();
          },
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: ClampingScrollPhysics(),
            ),
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          children: [
            // Header: Profile on Left + Bell & Settings Gear on Right
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      UiFeedback.click();
                      context.push(AppRoutes.profile);
                    },
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: context.accentBg,
                            shape: BoxShape.circle,
                            border: Border.all(color: context.accentBorder),
                          ),
                          clipBehavior: Clip.antiAlias,
                          alignment: Alignment.center,
                          child:
                              hasAvatar
                                  ? Image.file(
                                    File(appearance.avatarPath),
                                    width: 40,
                                    height: 40,
                                    fit: BoxFit.cover,
                                    errorBuilder:
                                        (_, _, _) => Text(
                                          initial,
                                          style: AppTypography.cardHeading
                                              .copyWith(
                                                color: context.accentText,
                                                fontSize: 16,
                                              ),
                                        ),
                                  )
                                  : Text(
                                    initial,
                                    style: AppTypography.cardHeading.copyWith(
                                      color: context.accentText,
                                      fontSize: 16,
                                    ),
                                  ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                profileName.isEmpty
                                    ? 'Halo, Jufa'
                                    : 'Halo, $profileName',
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.pageTitle.copyWith(
                                  fontSize: 17,
                                ),
                              ),
                              Text(
                                'Jufa Store  |  ${DateFormatter.shortDayMonth(DateTime.now())}',
                                style: AppTypography.micro,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Row(
                  children: [
                    _HeaderIconBtn(
                      icon: LucideIcons.bell,
                      highlighted: unreadNotifs > 0,
                      badgeCount: unreadNotifs,
                      onTap: () => context.push(AppRoutes.notifications),
                    ),
                    const SizedBox(width: 8),
                    _HeaderIconBtn(
                      icon: LucideIcons.settings,
                      onTap: () => context.push(AppRoutes.appSettings),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            StockSummaryCard(
                  totalRobux: totalRobux,
                  todayOmzet: todayOmzet,
                  todayProfit: todayProfit,
                )
                .animate()
                .fadeIn(duration: AppMotion.cardEntrance)
                .slideY(begin: 0.05, end: 0),
            const SizedBox(height: 12),
            SellingRateCard(
                  sellRate: sellRate,
                  onEdit: () => _showEditRateSheet(context, ref),
                )
                .animate(delay: AppMotion.cardStagger)
                .fadeIn(duration: AppMotion.cardEntrance)
                .slideY(begin: 0.05, end: 0),
            if (unpaidLoans.isNotEmpty) ...[
              const SizedBox(height: 12),
              LoanReminderCard(
                    batch: unpaidLoans.first,
                    onTap:
                        () => context.push(
                          '${AppRoutes.stockDetail}/${unpaidLoans.first.id}',
                        ),
                  )
                  .animate(delay: AppMotion.cardStagger * 2)
                  .fadeIn(duration: AppMotion.cardEntrance)
                  .slideY(begin: 0.05, end: 0),
            ],
            if (unpaidSales.isNotEmpty) ...[
              const SizedBox(height: 12),
              SurfaceCard(
                onTap: () => context.push(AppRoutes.unpaidSales),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                borderColor: context.accentBorder,
                child: Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: context.accentBg,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        LucideIcons.wallet,
                        size: 16,
                        color: context.accentText,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Piutang Kasbon (${unpaidSales.length} Transaksi)',
                            style: AppTypography.bodyMedium.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            'Belum lunas: ${CurrencyFormatter.rupiah(totalReceivables)}',
                            style: AppTypography.micro,
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      LucideIcons.chevronRight,
                      size: 16,
                      color: context.textSecondary,
                    ),
                  ],
                ),
              ),
            ],
            if (expiringSubs.isNotEmpty) ...[
              const SizedBox(height: 12),
              SurfaceCard(
                onTap: () => context.push(AppRoutes.subscriptions),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                borderColor: context.accentBorder,
                child: Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: context.accentBg,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        LucideIcons.repeat,
                        size: 16,
                        color: context.accentText,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Perpanjangan App (${expiringSubs.length} Pelanggan)',
                            style: AppTypography.bodyMedium.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            '${expiringSubs.first.productName} segera habis — ketuk follow-up WA',
                            style: AppTypography.micro,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      LucideIcons.chevronRight,
                      size: 16,
                      color: context.textSecondary,
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 12),
            SalesTrendChartCard(
                  filter: trendFilter,
                  points: trendPoints,
                  totalAmount: trendTotal,
                  onPickDate: () => _pickTrendDate(context, ref),
                  onToggleMode: () {
                    ref
                        .read(dashboardTrendFilterProvider.notifier)
                        .state = TrendFilter(
                      date: trendFilter.date,
                      isMonthly: !trendFilter.isMonthly,
                    );
                  },
                )
                .animate(delay: AppMotion.cardStagger * 3)
                .fadeIn(duration: AppMotion.cardEntrance)
                .slideY(begin: 0.05, end: 0),
            const SizedBox(height: 12),
            ProfitLineChartCard(sales: allSales, filter: trendFilter)
                .animate(delay: AppMotion.cardStagger * 4)
                .fadeIn(duration: AppMotion.cardEntrance)
                .slideY(begin: 0.05, end: 0),
            if (webEnabled && pendingOrders.isNotEmpty) ...[
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Pesanan Masuk Web',
                    style: AppTypography.cardHeading,
                  ),
                  GestureDetector(
                    onTap: () => context.push(AppRoutes.webOrders),
                    child: Text(
                      'Semua (${pendingOrders.length})',
                      style: AppTypography.caption.copyWith(
                        color: context.accentText,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SurfaceCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                onTap:
                    () => context.push(
                      '${AppRoutes.webOrderDetail}/${pendingOrders.first.id}',
                    ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            pendingOrders.first.customerName,
                            style: AppTypography.bodyMedium,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${pendingOrders.first.productName}  |  ${CurrencyFormatter.rupiah(pendingOrders.first.totalPrice)}',
                            style: AppTypography.micro,
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 7,
                      ),
                      decoration: context.accentFillDecoration(
                        borderRadius: 14,
                      ),
                      child: Text(
                        'Proses',
                        style: AppTypography.micro.copyWith(
                          color: context.onAccent,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
        ),
      ),
    );
  }
}

class _HeaderIconBtn extends StatefulWidget {
  const _HeaderIconBtn({
    required this.icon,
    required this.onTap,
    this.highlighted = false,
    this.badgeCount = 0,
  });

  final IconData icon;
  final VoidCallback onTap;
  final bool highlighted;
  final int badgeCount;

  @override
  State<_HeaderIconBtn> createState() => _HeaderIconBtnState();
}

class _HeaderIconBtnState extends State<_HeaderIconBtn> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        UiFeedback.click();
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.90 : 1.0,
        duration: AppMotion.microPress,
        curve: AppMotion.smoothCurve,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color:
                    widget.highlighted ? context.accentBg : context.surfaceCard,
                shape: BoxShape.circle,
                border: Border.all(
                  color:
                      widget.highlighted
                          ? context.accentBorder
                          : context.subtleBorder,
                ),
              ),
              alignment: Alignment.center,
              child: Icon(
                widget.icon,
                size: 17,
                color:
                    widget.highlighted
                        ? context.accentText
                        : context.textPrimary,
              ),
            ),
            if (widget.badgeCount > 0)
              Positioned(
                right: -2,
                top: -2,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 1,
                  ),
                  decoration: context.accentFillDecoration(borderRadius: 8),
                  child: Text(
                    '${widget.badgeCount}',
                    style: AppTypography.micro.copyWith(
                      color: context.onAccent,
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

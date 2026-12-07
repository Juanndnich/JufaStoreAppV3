import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_theme_ext.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/ui_feedback.dart';
import '../../../../core/widgets/surface_card.dart';
import '../controllers/dashboard_controller.dart';

class SalesTrendChartCard extends StatelessWidget {
  const SalesTrendChartCard({
    super.key,
    required this.filter,
    required this.points,
    required this.totalAmount,
    required this.onPickDate,
    required this.onToggleMode,
  });

  final TrendFilter filter;
  final List<TrendBarPoint> points;
  final int totalAmount;
  final VoidCallback onPickDate;
  final VoidCallback onToggleMode;

  @override
  Widget build(BuildContext context) {
    final maxVal = points.fold<int>(
      0,
      (prev, e) => e.amount > prev ? e.amount : prev,
    );
    final maxY = maxVal > 0 ? maxVal * 1.25 : 100.0;

    int peakIndex = -1;
    if (maxVal > 0) {
      peakIndex = points.indexWhere((p) => p.amount == maxVal);
    }

    final subtitleLabel =
        filter.isMonthly
            ? DateFormatter.monthYear(filter.date)
            : _isToday(filter.date)
            ? 'Hari Ini'
            : DateFormatter.shortDate(filter.date);

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    UiFeedback.softClick();
                    onToggleMode();
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Tren Penjualan',
                        style: AppTypography.cardHeading,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$subtitleLabel  |  ${CurrencyFormatter.rupiah(totalAmount)}',
                        style: AppTypography.caption.copyWith(
                          color: context.accentText,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              GestureDetector(
                onTap: () {
                  UiFeedback.click();
                  onPickDate();
                },
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: context.surfaceInput,
                    borderRadius: BorderRadius.circular(11),
                    border: Border.all(color: context.accentBorder),
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    LucideIcons.calendar,
                    size: 16,
                    color: context.accentText,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 120,
            child: TweenAnimationBuilder<double>(
              key: ValueKey(
                'bar_${filter.isMonthly}_${filter.date.year}_${filter.date.month}_${filter.date.day}_$totalAmount',
              ),
              tween: Tween<double>(begin: 0.0, end: 1.0),
              duration: const Duration(milliseconds: 680),
              curve: AppMotion.smoothCurve,
              builder: (context, progress, _) {
                return BarChart(
                  BarChartData(
                    alignment: BarChartAlignment.spaceAround,
                    maxY: maxY,
                    minY: 0,
                    gridData: const FlGridData(show: false),
                    borderData: FlBorderData(show: false),
                    barTouchData: BarTouchData(enabled: false),
                    titlesData: FlTitlesData(
                      topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      leftTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 22,
                          getTitlesWidget: (val, _) {
                            final i = val.toInt();
                            if (i < 0 || i >= points.length) {
                              return const SizedBox.shrink();
                            }
                            final isPeak = i == peakIndex;
                            return Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text(
                                points[i].label,
                                style: AppTypography.micro.copyWith(
                                  color:
                                      isPeak
                                          ? context.accentText
                                          : AppColors.textMuted,
                                  fontWeight:
                                      isPeak
                                          ? FontWeight.w700
                                          : FontWeight.w400,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    barGroups: List.generate(points.length, (i) {
                      final p = points[i];
                      final isPeak = i == peakIndex;
                      final targetY =
                          maxVal == 0
                              ? maxY * 0.06
                              : p.amount.toDouble();
                      final animatedY = targetY * progress;
                      return BarChartGroupData(
                        x: i,
                        barRods: [
                          BarChartRodData(
                            toY: animatedY,
                            width: points.length <= 4 ? 32 : 22,
                            borderRadius: BorderRadius.circular(8),
                            color:
                                isPeak
                                    ? (context.isGradientTheme
                                        ? null
                                        : context.accent)
                                    : context.subtleBorder,
                            gradient:
                                isPeak && context.isGradientTheme
                                    ? LinearGradient(
                                      begin: Alignment.bottomCenter,
                                      end: Alignment.topCenter,
                                      colors: [context.accent2, context.accent],
                                    )
                                    : null,
                          ),
                        ],
                      );
                    }),
                  ),
                  duration: Duration.zero,
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  bool _isToday(DateTime dt) {
    final now = DateTime.now();
    return dt.year == now.year && dt.month == now.month && dt.day == now.day;
  }
}

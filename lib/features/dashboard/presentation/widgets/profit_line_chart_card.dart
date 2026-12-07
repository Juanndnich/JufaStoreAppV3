import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_theme_ext.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/micro_badge.dart';
import '../../../../core/widgets/surface_card.dart';
import '../controllers/dashboard_controller.dart';

class ProfitLineChartCard extends StatelessWidget {
  const ProfitLineChartCard({
    super.key,
    required this.sales,
    required this.filter,
  });

  final List<SalesTransaction> sales;
  final TrendFilter filter;

  bool _isToday(DateTime dt) {
    final now = DateTime.now();
    return dt.year == now.year && dt.month == now.month && dt.day == now.day;
  }

  @override
  Widget build(BuildContext context) {
    final List<double> values;
    final List<String> labels;
    final String periodLabel;
    final String badgeLabel;

    if (filter.isMonthly) {
      // Monthly breakdown into 4 weeks matching the Bar Chart
      labels = const ['M1', 'M2', 'M3', 'M4'];
      values = List<double>.filled(4, 0);
      for (final s in sales) {
        if (s.saleDate.year == filter.date.year &&
            s.saleDate.month == filter.date.month) {
          final weekIdx = ((s.saleDate.day - 1) ~/ 8).clamp(0, 3);
          values[weekIdx] += s.profitAmount.toDouble();
        }
      }
      periodLabel = DateFormatter.monthYear(filter.date);
      badgeLabel = 'Bulanan';
    } else {
      // 7-day window ending on the selected date from the Bar Chart calendar
      final anchor = DateTime(
        filter.date.year,
        filter.date.month,
        filter.date.day,
      );
      values = List<double>.filled(7, 0);
      labels = <String>[];
      for (var i = 0; i < 7; i++) {
        final d = anchor.subtract(Duration(days: 6 - i));
        labels.add('${d.day}');
        for (final s in sales) {
          if (s.saleDate.year == d.year &&
              s.saleDate.month == d.month &&
              s.saleDate.day == d.day) {
            values[i] += s.profitAmount.toDouble();
          }
        }
      }
      periodLabel =
          _isToday(filter.date)
              ? '7 Hari Terakhir'
              : '7 Hari s/d ${DateFormatter.shortDate(filter.date)}';
      badgeLabel = '7 Hari';
    }

    final totalProfit = values.fold<double>(0, (a, b) => a + b).round();
    final maxVal = values.fold<double>(0, (a, b) => b > a ? b : a);
    final minVal = values.fold<double>(0, (a, b) => b < a ? b : a);
    final maxY = maxVal > 0 ? maxVal * 1.25 : 100.0;
    final minY = minVal < 0 ? minVal * 1.25 : 0.0;
    final lastIdx = labels.length - 1;

    return SurfaceCard(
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
                    const Text(
                      'Diagram Garis Profit',
                      style: AppTypography.cardHeading,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$periodLabel  |  ${CurrencyFormatter.rupiah(totalProfit, showPlus: true)}',
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.micro.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              MicroBadge(
                label:
                    totalProfit > 0
                        ? badgeLabel
                        : totalProfit < 0
                        ? 'Rugi'
                        : 'Rp 0',
                tone:
                    totalProfit > 0
                        ? MicroBadgeTone.lime
                        : totalProfit < 0
                        ? MicroBadgeTone.danger
                        : MicroBadgeTone.neutral,
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 108,
            child: TweenAnimationBuilder<double>(
              key: ValueKey(
                'line_${filter.isMonthly}_${filter.date.year}_${filter.date.month}_${filter.date.day}_$totalProfit',
              ),
              tween: Tween<double>(begin: 0.0, end: 1.0),
              duration: const Duration(milliseconds: 680),
              curve: AppMotion.smoothCurve,
              builder: (context, progress, _) {
                final spots = List.generate(
                  values.length,
                  (i) => FlSpot(
                    i.toDouble(),
                    (values[i].clamp(minY, maxY)) * progress,
                  ),
                );

                return LineChart(
                  LineChartData(
                    minX: 0,
                    maxX: lastIdx.toDouble(),
                    minY: minY,
                    maxY: maxY,
                    gridData: const FlGridData(show: false),
                    borderData: FlBorderData(show: false),
                    lineTouchData: const LineTouchData(enabled: false),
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
                          interval: 1,
                          reservedSize: 22,
                          getTitlesWidget: (val, _) {
                            final idx = val.toInt();
                            if (idx < 0 || idx >= labels.length) {
                              return const SizedBox.shrink();
                            }
                            final isHighlighted = idx == lastIdx;
                            return Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text(
                                labels[idx],
                                style: AppTypography.micro.copyWith(
                                  color:
                                      isHighlighted
                                          ? context.accentText
                                          : AppColors.textMuted,
                                  fontWeight:
                                      isHighlighted
                                          ? FontWeight.w700
                                          : FontWeight.w400,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    lineBarsData: [
                      LineChartBarData(
                        spots: spots,
                        isCurved: true,
                        preventCurveOverShooting: true,
                        curveSmoothness: 0.35,
                        color: context.isGradientTheme ? null : context.accent,
                        gradient:
                            context.isGradientTheme
                                ? context.accentGradient
                                : null,
                        barWidth: 2.6,
                        isStrokeCapRound: true,
                        dotData: FlDotData(
                          show: true,
                          getDotPainter:
                              (spot, _, __, index) => FlDotCirclePainter(
                                radius: index == lastIdx ? 4 : 2.5,
                                color:
                                    context.isGradientTheme &&
                                            index == lastIdx
                                        ? context.accent2
                                        : context.accent,
                                strokeWidth: index == lastIdx ? 1.5 : 0,
                                strokeColor: context.surfaceCard,
                              ),
                        ),
                        belowBarData: BarAreaData(
                          show: true,
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              context.accent.withValues(alpha: 0.25),
                              (context.isGradientTheme
                                      ? context.accent2
                                      : context.accent)
                                  .withValues(alpha: 0.0),
                            ],
                          ),
                        ),
                      ),
                    ],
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
}

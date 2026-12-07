import 'package:material_ui/material_ui.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_ext.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/surface_card.dart';

class StockSummaryCard extends StatelessWidget {
  const StockSummaryCard({
    super.key,
    required this.totalRobux,
    required this.todayOmzet,
    required this.todayProfit,
  });

  final int totalRobux;
  final int todayOmzet;
  final int todayProfit;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      borderColor: context.accentBorder,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Total Stock Robux', style: AppTypography.label),
          const SizedBox(height: 4),
          Text(
            CurrencyFormatter.robux(totalRobux),
            style: AppTypography.display.copyWith(color: context.accentText),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Omzet Hari Ini', style: AppTypography.micro),
                    const SizedBox(height: 2),
                    Text(
                      CurrencyFormatter.rupiah(todayOmzet),
                      style: AppTypography.cardHeading,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text('Profit Bersih', style: AppTypography.micro),
                  const SizedBox(height: 2),
                  Text(
                    CurrencyFormatter.rupiah(todayProfit, showPlus: true),
                    style: AppTypography.cardHeading.copyWith(
                      color:
                          todayProfit >= 0
                              ? context.accentText
                              : AppColors.dangerText,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_ext.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/surface_card.dart';

class SellingRateCard extends StatelessWidget {
  const SellingRateCard({
    super.key,
    required this.sellRate,
    required this.onEdit,
  });

  final double sellRate;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Rate Jual Robux', style: AppTypography.micro),
                const SizedBox(height: 2),
                Text(
                  sellRate > 0
                      ? '${CurrencyFormatter.rupiah(sellRate)} / R\$'
                      : 'Belum diatur',
                  style: AppTypography.pageTitle.copyWith(
                    fontSize: 17,
                    color:
                        sellRate > 0
                            ? context.accentText
                            : AppColors.warningText,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: onEdit,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: context.surfaceInput,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: context.subtleBorder),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    LucideIcons.pencil,
                    size: 13,
                    color: context.accentText,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Atur Rate',
                    style: AppTypography.micro.copyWith(
                      color: context.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

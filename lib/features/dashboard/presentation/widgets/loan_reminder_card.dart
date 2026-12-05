import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/surface_card.dart';

class LoanReminderCard extends StatelessWidget {
  const LoanReminderCard({super.key, required this.batch, required this.onTap});

  final StockBatche batch;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final due = batch.dueDate!;
    return SurfaceCard(
      onTap: onTap,
      backgroundColor: AppColors.warningBg,
      borderColor: AppColors.warningBorder,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          const Icon(LucideIcons.clock, size: 18, color: AppColors.warningText),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Jatuh Tempo ${DateFormatter.relativeDue(due)} (${DateFormatter.shortDayMonth(due)})',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.warningText,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Dana Pinjaman ${CurrencyFormatter.rupiah(batch.loanAmount)} — ${batch.sourceName}',
                  style: AppTypography.micro.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            'Cek →',
            style: AppTypography.caption.copyWith(color: AppColors.warningText),
          ),
        ],
      ),
    );
  }
}

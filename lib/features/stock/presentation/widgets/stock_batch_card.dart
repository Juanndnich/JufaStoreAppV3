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
import '../../domain/stock_batch_model.dart';

class StockBatchCard extends StatelessWidget {
  const StockBatchCard({super.key, required this.batch, required this.onTap});

  final StockBatche batch;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final funding = FundingSource.fromKey(batch.fundingSource);
    final progress =
        batch.initialRobux > 0
            ? (batch.remainingRobux / batch.initialRobux).clamp(0.0, 1.0)
            : 0.0;
    final hasUnpaidLoan =
        !batch.isLoanPaid && batch.loanAmount > 0 && batch.dueDate != null;

    return SurfaceCard(
      onTap: onTap,
      borderColor: hasUnpaidLoan ? AppColors.warningBorder : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(batch.sourceName, style: AppTypography.cardHeading),
                    const SizedBox(height: 2),
                    Text(
                      DateFormatter.shortDate(batch.purchaseDate),
                      style: AppTypography.micro,
                    ),
                  ],
                ),
              ),
              MicroBadge(
                label: funding.label,
                tone:
                    funding == FundingSource.personal
                        ? MicroBadgeTone.lime
                        : MicroBadgeTone.neutral,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Sisa Stock', style: AppTypography.label),
              Text(
                '${CurrencyFormatter.number(batch.remainingRobux)} / ${CurrencyFormatter.robux(batch.initialRobux)}',
                style: AppTypography.bodyMedium.copyWith(
                  color: context.accentText,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: progress),
              duration: AppMotion.chartGrow,
              curve: AppMotion.defaultCurve,
              builder: (context, value, _) {
                return Container(
                  height: 7,
                  width: double.infinity,
                  color: context.surfaceInput,
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: value.clamp(0.0, 1.0),
                    child: Container(
                      decoration: context.accentFillDecoration(borderRadius: 4),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Rate: ${CurrencyFormatter.rupiah(batch.buyRate)} / R\$',
                style: AppTypography.micro.copyWith(
                  color: context.textSecondary,
                ),
              ),
              Text(
                'Modal: ${CurrencyFormatter.rupiah(batch.totalCost)}',
                style: AppTypography.micro.copyWith(
                  color: context.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          if (hasUnpaidLoan) ...[
            const SizedBox(height: 8),
            Text(
              'Jatuh tempo: ${DateFormatter.shortDayMonth(batch.dueDate!)} (${DateFormatter.relativeDue(batch.dueDate!)})',
              style: AppTypography.micro.copyWith(
                color: AppColors.warningText,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

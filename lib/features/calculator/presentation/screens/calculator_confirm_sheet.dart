import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/dark_alert_dialog.dart';
import '../../../../core/widgets/primary_lime_button.dart';
import '../../../sales/data/sales_repository.dart';
import '../controllers/calculator_controller.dart';

class CalculatorConfirmSheet extends ConsumerStatefulWidget {
  const CalculatorConfirmSheet({super.key, required this.result});

  final CalculatorResult result;

  static Future<void> show(BuildContext context, CalculatorResult result) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.bgCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => CalculatorConfirmSheet(result: result),
    );
  }

  @override
  ConsumerState<CalculatorConfirmSheet> createState() =>
      _CalculatorConfirmSheetState();
}

class _CalculatorConfirmSheetState
    extends ConsumerState<CalculatorConfirmSheet> {
  final _robloxUserCtrl = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _robloxUserCtrl.dispose();
    super.dispose();
  }

  Future<void> _confirmSave() async {
    setState(() => _saving = true);
    try {
      await ref
          .read(salesRepositoryProvider)
          .recordRobuxSale(
            robuxAmount: widget.result.grossRobuxWithTax,
            sellRate: widget.result.ratePerRobux,
            totalPrice: widget.result.sellPrice,
            saleDate: DateTime.now(),
            robloxUsername: _robloxUserCtrl.text,
            notes: 'Dicatat dari Kalkulator Robux',
          );
      if (!mounted) return;
      Navigator.of(context).pop();
      await DarkAlertDialog.showMessage(
        context,
        title: 'Penjualan Tercatat!',
        message:
            '${CurrencyFormatter.robux(widget.result.grossRobuxWithTax)} berhasil masuk riwayat penjualan & memotong stock aktif.',
        tone: AlertTone.success,
      );
    } catch (e) {
      if (!mounted) return;
      await DarkAlertDialog.showMessage(
        context,
        title: 'Gagal Mencatat',
        message: e.toString().replaceFirst('Bad state: ', ''),
        tone: AlertTone.danger,
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 16, 20, 24 + bottomInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.borderSubtle,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Konfirmasi Catat ke Penjualan',
            style: AppTypography.cardHeading,
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.bgInput,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.limeBorder),
            ),
            child: Column(
              children: [
                _SheetLine(
                  label: 'Stock Dipotong',
                  value: CurrencyFormatter.robux(
                    widget.result.grossRobuxWithTax,
                  ),
                ),
                const SizedBox(height: 6),
                _SheetLine(
                  label: 'Total Harga Jual',
                  value: CurrencyFormatter.rupiah(widget.result.sellPrice),
                ),
                const SizedBox(height: 6),
                _SheetLine(
                  label: 'Estimasi Laba',
                  value: CurrencyFormatter.rupiah(
                    widget.result.grossProfit,
                    showPlus: true,
                  ),
                  color:
                      widget.result.grossProfit >= 0
                          ? AppColors.accentLime
                          : AppColors.dangerText,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          const Text('Nama Akun Roblox (Opsional)', style: AppTypography.label),
          const SizedBox(height: 6),
          TextField(
            controller: _robloxUserCtrl,
            style: AppTypography.bodyMedium,
            decoration: const InputDecoration(hintText: 'Contoh: @jufaplayer'),
          ),
          const SizedBox(height: 16),
          PrimaryLimeButton(
            label: 'Simpan ke Riwayat Penjualan',
            isLoading: _saving,
            onPressed: _confirmSave,
          ),
        ],
      ),
    );
  }
}

class _SheetLine extends StatelessWidget {
  const _SheetLine({
    required this.label,
    required this.value,
    this.color = AppColors.textPrimary,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTypography.label),
        Text(
          value,
          style: AppTypography.bodyMedium.copyWith(
            color: color,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

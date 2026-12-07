import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_theme_ext.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/ui_feedback.dart';
import '../../../../core/widgets/dark_alert_dialog.dart';
import '../../../../core/widgets/primary_lime_button.dart';
import '../../../../core/widgets/surface_card.dart';
import '../../../dashboard/presentation/controllers/dashboard_controller.dart';
import '../../../stock/presentation/controllers/stock_controller.dart';
import '../controllers/calculator_controller.dart';
import 'calculator_confirm_sheet.dart';

class CalculatorMainScreen extends ConsumerStatefulWidget {
  const CalculatorMainScreen({super.key});

  @override
  ConsumerState<CalculatorMainScreen> createState() =>
      _CalculatorMainScreenState();
}

class _CalculatorMainScreenState extends ConsumerState<CalculatorMainScreen> {
  int _mode = 0; // 0: Uang -> Robux, 1: Robux -> Uang, 2: Cari Rate
  final _input1Ctrl = TextEditingController();
  final _input2Ctrl = TextEditingController();
  final _rateCtrl = TextEditingController();
  bool _rateManuallyEdited = false;

  @override
  void initState() {
    super.initState();
    final savedRate = ref.read(dashboardSellRateProvider);
    if (savedRate > 0) {
      _rateCtrl.text = CurrencyFormatter.rateNumber(savedRate);
    }
  }

  @override
  void dispose() {
    _input1Ctrl.dispose();
    _input2Ctrl.dispose();
    _rateCtrl.dispose();
    super.dispose();
  }

  void _switchMode(int next) {
    UiFeedback.softClick();
    setState(() {
      _mode = next;
      _input1Ctrl.clear();
      _input2Ctrl.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<double>(dashboardSellRateProvider, (_, nextRate) {
      if (!_rateManuallyEdited && nextRate > 0) {
        final formatted = CurrencyFormatter.rateNumber(nextRate);
        if (_rateCtrl.text != formatted) {
          _rateCtrl.text = formatted;
        }
      }
    });

    final effectiveRate = CurrencyFormatter.parseDouble(_rateCtrl.text);
    final avgBuyRate = ref.watch(activeAverageBuyRateProvider);

    final val1 = CurrencyFormatter.parseInt(_input1Ctrl.text);
    final val2 = CurrencyFormatter.parseInt(_input2Ctrl.text);

    final result = switch (_mode) {
      0 => RobuxCalculatorEngine.moneyToRobux(
        money: val1,
        sellRate: effectiveRate,
        avgBuyRate: avgBuyRate,
        includeGamepassTax: false,
      ),
      1 => RobuxCalculatorEngine.robuxToMoney(
        robux: val1,
        sellRate: effectiveRate,
        avgBuyRate: avgBuyRate,
        includeGamepassTax: false,
      ),
      _ => RobuxCalculatorEngine.findSellRate(
        robux: val1,
        sellPrice: val2,
        avgBuyRate: avgBuyRate,
      ),
    };

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: ListView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
          children: [
            const Text('Kalkulator Robux', style: AppTypography.pageTitle),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: context.surfaceCard,
                borderRadius: BorderRadius.circular(20),
                border:
                    context.isLightMode
                        ? Border.all(color: context.subtleBorder)
                        : null,
              ),
              child: Row(
                children: [
                  _CalcTab(
                    label: 'Uang → R\$',
                    selected: _mode == 0,
                    onTap: () => _switchMode(0),
                  ),
                  _CalcTab(
                    label: 'R\$ → Uang',
                    selected: _mode == 1,
                    onTap: () => _switchMode(1),
                  ),
                  _CalcTab(
                    label: 'Cari Rate',
                    selected: _mode == 2,
                    onTap: () => _switchMode(2),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(switch (_mode) {
                    0 => 'Nominal Uang (Rp) *',
                    1 => 'Jumlah Robux (R\$) *',
                    _ => 'Jumlah Robux Dijual *',
                  }, style: AppTypography.label),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _input1Ctrl,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => setState(() {}),
                    style: AppTypography.bodyMedium,
                    decoration: InputDecoration(
                      hintText: _mode == 0 ? 'Contoh: 50000' : 'Contoh: 500',
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (_mode == 2) ...[
                    const Text(
                      'Total Harga Jual (Rp) *',
                      style: AppTypography.label,
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _input2Ctrl,
                      keyboardType: TextInputType.number,
                      onChanged: (_) => setState(() {}),
                      style: AppTypography.bodyMedium,
                      decoration: const InputDecoration(
                        hintText: 'Contoh: 70000',
                      ),
                    ),
                  ] else ...[
                    const Text(
                      'Rate Jual / 1 Robux (Rp) *',
                      style: AppTypography.label,
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _rateCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      onChanged: (_) {
                        _rateManuallyEdited = true;
                        setState(() {});
                      },
                      style: AppTypography.bodyMedium.copyWith(
                        color: context.accentText,
                        fontWeight: FontWeight.w600,
                      ),
                      decoration: const InputDecoration(
                        hintText: 'Contoh: 140',
                        prefixText: 'Rp ',
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Bisa diisi bebas untuk simulasi rate jual & estimasi keuntungan.',
                      style: AppTypography.micro,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),
            SurfaceCard(
              borderColor: context.accentBorder,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(switch (_mode) {
                    0 => 'Hasil Konversi Robux',
                    1 => 'Hasil Harga Jual',
                    _ => 'Rate Jual per 1 Robux',
                  }, style: AppTypography.label),
                  const SizedBox(height: 4),
                  Text(
                    switch (_mode) {
                      0 => CurrencyFormatter.robux(result.robux),
                      1 => CurrencyFormatter.rupiah(result.sellPrice),
                      _ =>
                        'Rp ${result.ratePerRobux.toStringAsFixed(result.ratePerRobux % 1 == 0 ? 0 : 1)} / R\$',
                    },
                    style: AppTypography.display.copyWith(
                      color: context.accentText,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Divider(),
                  const SizedBox(height: 10),
                  if (_mode != 2)
                    _ResultRow(
                      label: 'Rate Jual Dipakai',
                      value:
                          effectiveRate > 0
                              ? '${CurrencyFormatter.rupiah(effectiveRate)} / R\$'
                              : 'Isi kolom rate di atas',
                      valueColor:
                          effectiveRate > 0
                              ? context.textPrimary
                              : AppColors.warningText,
                    ),
                  _ResultRow(
                    label: 'Estimasi Modal (Rate Stock)',
                    value: CurrencyFormatter.rupiah(result.modalCost),
                  ),
                  _ResultRow(
                    label: 'Estimasi Laba Kotor',
                    value: CurrencyFormatter.rupiah(
                      result.grossProfit,
                      showPlus: true,
                    ),
                    valueColor:
                        result.grossProfit >= 0
                            ? context.accentText
                            : AppColors.dangerText,
                  ),
                ],
              ),
            ),
            if (_mode == 0 || _mode == 1) ...[
              const SizedBox(height: 16),
              PrimaryLimeButton(
                label: 'Catat ke Penjualan',
                onPressed: () async {
                  if (effectiveRate <= 0) {
                    await DarkAlertDialog.showMessage(
                      context,
                      title: 'Rate Jual Kosong',
                      message:
                          'Isi kolom Rate Jual / 1 Robux di atas terlebih dahulu.',
                      tone: AlertTone.warning,
                    );
                    return;
                  }
                  if (result.robux <= 0 || result.sellPrice <= 0) {
                    await DarkAlertDialog.showMessage(
                      context,
                      title: 'Nominal Belum Diisi',
                      message: 'Masukkan nilai yang ingin dihitung dulu.',
                      tone: AlertTone.warning,
                    );
                    return;
                  }
                  final saved = await CalculatorConfirmSheet.show(
                    context,
                    result,
                  );
                  if (saved == true && context.mounted) {
                    await DarkAlertDialog.showMessage(
                      context,
                      title: 'Penjualan Tercatat!',
                      message:
                          '${CurrencyFormatter.robux(result.grossRobuxWithTax)} berhasil masuk riwayat penjualan & memotong stock aktif.',
                      tone: AlertTone.success,
                    );
                  }
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CalcTab extends StatelessWidget {
  const _CalcTab({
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
                  ? context.accentFillDecoration(borderRadius: 16)
                  : BoxDecoration(borderRadius: BorderRadius.circular(16)),
          alignment: Alignment.center,
          child: Text(
            label,
            style: AppTypography.micro.copyWith(
              color: selected ? context.onAccent : context.textSecondary,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

class _ResultRow extends StatelessWidget {
  const _ResultRow({required this.label, required this.value, this.valueColor});

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTypography.label),
          Text(
            value,
            style: AppTypography.bodyMedium.copyWith(
              color: valueColor ?? context.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

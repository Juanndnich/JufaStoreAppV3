import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/ui_feedback.dart';
import '../../../../core/widgets/dark_alert_dialog.dart';
import '../../../../core/widgets/primary_lime_button.dart';
import '../../../../core/widgets/surface_card.dart';
import '../../../dashboard/presentation/controllers/dashboard_controller.dart';
import '../../../stock/presentation/controllers/stock_controller.dart';
import '../../data/sales_repository.dart';

class RecordSaleScreen extends ConsumerStatefulWidget {
  const RecordSaleScreen({super.key});

  @override
  ConsumerState<RecordSaleScreen> createState() => _RecordSaleScreenState();
}

class _RecordSaleScreenState extends ConsumerState<RecordSaleScreen> {
  int _tab = 0; // 0: Robux, 1: App Premium

  // Robux form
  final _robloxUserCtrl = TextEditingController();
  final _robuxQtyCtrl = TextEditingController();

  // App Premium form
  final _appNameCtrl = TextEditingController();
  final _durationCtrl = TextEditingController();
  final _nominalCtrl = TextEditingController();

  DateTime _saleDate = DateTime.now();
  bool _saving = false;

  @override
  void dispose() {
    _robloxUserCtrl.dispose();
    _robuxQtyCtrl.dispose();
    _appNameCtrl.dispose();
    _durationCtrl.dispose();
    _nominalCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _saleDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null && mounted) {
      final now = DateTime.now();
      setState(
        () =>
            _saleDate = DateTime(
              picked.year,
              picked.month,
              picked.day,
              now.hour,
              now.minute,
              now.second,
            ),
      );
    }
  }

  Future<void> _saveRobuxSale() async {
    final qty = CurrencyFormatter.parseInt(_robuxQtyCtrl.text);
    final sellRate = ref.read(dashboardSellRateProvider);

    if (qty <= 0) {
      await DarkAlertDialog.showMessage(
        context,
        title: 'Jumlah Robux Kosong',
        message: 'Masukkan jumlah Robux yang terjual.',
        tone: AlertTone.warning,
      );
      return;
    }
    if (sellRate <= 0) {
      await DarkAlertDialog.showMessage(
        context,
        title: 'Rate Jual Belum Diatur',
        message:
            'Atur Rate Jual / 1 Robux terlebih dahulu di Dashboard atau Settings.',
        tone: AlertTone.warning,
      );
      return;
    }

    final totalPrice = (qty * sellRate).round();
    setState(() => _saving = true);
    try {
      await ref
          .read(salesRepositoryProvider)
          .recordRobuxSale(
            robuxAmount: qty,
            sellRate: sellRate,
            totalPrice: totalPrice,
            saleDate: _saleDate,
            robloxUsername: _robloxUserCtrl.text,
          );
      if (!mounted) return;
      _robloxUserCtrl.clear();
      _robuxQtyCtrl.clear();
      setState(() => _saleDate = DateTime.now());
      await DarkAlertDialog.showMessage(
        context,
        title: 'Transaksi Berhasil Disimpan!',
        message:
            'Penjualan ${CurrencyFormatter.robux(qty)} (${CurrencyFormatter.rupiah(totalPrice)}) tercatat di riwayat & stock aktif otomatis terpotong.',
        tone: AlertTone.success,
      );
    } catch (e) {
      if (!mounted) return;
      await DarkAlertDialog.showMessage(
        context,
        title: 'Gagal Menyimpan Penjualan',
        message: e.toString().replaceFirst('Bad state: ', ''),
        tone: AlertTone.danger,
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _savePremiumAppSale() async {
    final appName = _appNameCtrl.text.trim();
    final duration = _durationCtrl.text.trim();
    final nominal = CurrencyFormatter.parseInt(_nominalCtrl.text);

    if (appName.isEmpty || duration.isEmpty || nominal <= 0) {
      await DarkAlertDialog.showMessage(
        context,
        title: 'Data Belum Lengkap',
        message: 'Isi Nama Aplikasi, Durasi, dan Nominal Pembayaran.',
        tone: AlertTone.warning,
      );
      return;
    }

    setState(() => _saving = true);
    try {
      await ref
          .read(salesRepositoryProvider)
          .recordPremiumAppSale(
            appName: appName,
            durationLabel: duration,
            totalPrice: nominal,
            saleDate: _saleDate,
          );
      if (!mounted) return;
      _appNameCtrl.clear();
      _durationCtrl.clear();
      _nominalCtrl.clear();
      setState(() => _saleDate = DateTime.now());
      await DarkAlertDialog.showMessage(
        context,
        title: 'Penjualan App Premium Tercatat!',
        message:
            '$appName ($duration) sebesar ${CurrencyFormatter.rupiah(nominal)} berhasil masuk ke riwayat penjualan.',
        tone: AlertTone.success,
      );
    } catch (e) {
      if (!mounted) return;
      await DarkAlertDialog.showMessage(
        context,
        title: 'Gagal Menyimpan Penjualan',
        message: e.toString().replaceFirst('Bad state: ', ''),
        tone: AlertTone.danger,
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sellRate = ref.watch(dashboardSellRateProvider);
    final activeBatches =
        ref.watch(activeStockBatchesProvider).valueOrNull ?? [];
    final qty = CurrencyFormatter.parseInt(_robuxQtyCtrl.text);
    final estPrice = (qty * sellRate).round();

    int estCost = 0;
    if (qty > 0 && activeBatches.isNotEmpty) {
      int rem = qty;
      double fifoCost = 0;
      double lastRate = activeBatches.last.buyRate;
      for (final b in activeBatches) {
        if (rem <= 0) break;
        final take = rem <= b.remainingRobux ? rem : b.remainingRobux;
        fifoCost += take * b.buyRate;
        rem -= take;
        lastRate = b.buyRate;
      }
      if (rem > 0) {
        fifoCost += rem * lastRate;
      }
      estCost = fifoCost.round();
    }
    final estProfit = estPrice - estCost;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Catat Penjualan', style: AppTypography.pageTitle),
                GestureDetector(
                  onTap: () {
                    UiFeedback.click();
                    context.push(AppRoutes.salesHistory);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.bgCard,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.borderSubtle),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          LucideIcons.history,
                          size: 14,
                          color: AppColors.accentLime,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Riwayat',
                          style: AppTypography.micro.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.bgCard,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  _TabPill(
                    label: 'Robux',
                    selected: _tab == 0,
                    onTap: () => setState(() => _tab = 0),
                  ),
                  _TabPill(
                    label: 'App Premium',
                    selected: _tab == 1,
                    onTap: () => setState(() => _tab = 1),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            AnimatedSwitcher(
              duration: AppMotion.pageTransition,
              child:
                  _tab == 0
                      ? Column(
                        key: const ValueKey('form_robux'),
                        children: [
                          SurfaceCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Nama Akun Roblox (Opsional)',
                                  style: AppTypography.label,
                                ),
                                const SizedBox(height: 6),
                                TextField(
                                  controller: _robloxUserCtrl,
                                  style: AppTypography.bodyMedium,
                                  decoration: const InputDecoration(
                                    hintText: 'Contoh: @jufaplayer',
                                  ),
                                ),
                                const SizedBox(height: 12),
                                const Text(
                                  'Jumlah Robux *',
                                  style: AppTypography.label,
                                ),
                                const SizedBox(height: 6),
                                TextField(
                                  controller: _robuxQtyCtrl,
                                  keyboardType: TextInputType.number,
                                  onChanged: (_) => setState(() {}),
                                  style: AppTypography.bodyMedium,
                                  decoration: const InputDecoration(
                                    hintText: '500',
                                  ),
                                ),
                                const SizedBox(height: 12),
                                const Text(
                                  'Tanggal Pembelian',
                                  style: AppTypography.label,
                                ),
                                const SizedBox(height: 6),
                                _DateRow(
                                  value: DateFormatter.shortDate(_saleDate),
                                  onTap: _pickDate,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),
                          SurfaceCard(
                            borderColor: AppColors.limeBorder,
                            child: Column(
                              children: [
                                _SummaryLine(
                                  label: 'Rate Jual Aktif',
                                  value:
                                      sellRate > 0
                                          ? '${CurrencyFormatter.rupiah(sellRate)} / R\$'
                                          : 'Belum diatur',
                                  valueColor:
                                      sellRate > 0
                                          ? AppColors.textPrimary
                                          : AppColors.warningText,
                                ),
                                const SizedBox(height: 8),
                                _SummaryLine(
                                  label: 'Estimasi Harga Jual',
                                  value: CurrencyFormatter.rupiah(estPrice),
                                ),
                                const SizedBox(height: 8),
                                _SummaryLine(
                                  label: 'Estimasi Keuntungan',
                                  value: CurrencyFormatter.rupiah(
                                    estProfit,
                                    showPlus: true,
                                  ),
                                  valueColor:
                                      estProfit >= 0
                                          ? AppColors.accentLime
                                          : AppColors.dangerText,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 18),
                          PrimaryLimeButton(
                            label: 'Simpan Penjualan Robux',
                            isLoading: _saving,
                            onPressed: _saveRobuxSale,
                          ),
                        ],
                      )
                      : Column(
                        key: const ValueKey('form_app_premium'),
                        children: [
                          SurfaceCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Nama Aplikasi *',
                                  style: AppTypography.label,
                                ),
                                const SizedBox(height: 6),
                                TextField(
                                  controller: _appNameCtrl,
                                  style: AppTypography.bodyMedium,
                                  decoration: const InputDecoration(
                                    hintText:
                                        'Contoh: Netflix Private / Canva Pro',
                                  ),
                                ),
                                const SizedBox(height: 12),
                                const Text(
                                  'Durasi *',
                                  style: AppTypography.label,
                                ),
                                const SizedBox(height: 6),
                                TextField(
                                  controller: _durationCtrl,
                                  style: AppTypography.bodyMedium,
                                  decoration: const InputDecoration(
                                    hintText: 'Contoh: 1 Bulan / 7 Hari',
                                  ),
                                ),
                                const SizedBox(height: 12),
                                const Text(
                                  'Tanggal Pembelian',
                                  style: AppTypography.label,
                                ),
                                const SizedBox(height: 6),
                                _DateRow(
                                  value: DateFormatter.shortDate(_saleDate),
                                  onTap: _pickDate,
                                ),
                                const SizedBox(height: 12),
                                const Text(
                                  'Nominal Pembayaran *',
                                  style: AppTypography.label,
                                ),
                                const SizedBox(height: 6),
                                TextField(
                                  controller: _nominalCtrl,
                                  keyboardType: TextInputType.number,
                                  style: AppTypography.bodyMedium,
                                  decoration: const InputDecoration(
                                    hintText: 'Rp 0',
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 18),
                          PrimaryLimeButton(
                            label: 'Simpan Penjualan App Premium',
                            isLoading: _saving,
                            onPressed: _savePremiumAppSale,
                          ),
                        ],
                      ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TabPill extends StatelessWidget {
  const _TabPill({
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
          decoration: BoxDecoration(
            color: selected ? AppColors.accentLime : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: AppTypography.label.copyWith(
              color: selected ? AppColors.textOnLime : AppColors.textSecondary,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

class _DateRow extends StatelessWidget {
  const _DateRow({required this.value, required this.onTap});

  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: AppColors.bgInput,
          borderRadius: BorderRadius.circular(11),
          border: Border.all(color: AppColors.borderSubtle),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(value, style: AppTypography.bodyMedium),
            const Icon(
              LucideIcons.calendar,
              size: 16,
              color: AppColors.accentLime,
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryLine extends StatelessWidget {
  const _SummaryLine({
    required this.label,
    required this.value,
    this.valueColor = AppColors.textPrimary,
  });

  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTypography.label),
        Text(
          value,
          style: AppTypography.bodyMedium.copyWith(
            color: valueColor,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

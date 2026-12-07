import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_theme_ext.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/ui_feedback.dart';
import '../../../../core/widgets/dark_alert_dialog.dart';
import '../../../../core/widgets/primary_lime_button.dart';
import '../../../../core/widgets/surface_card.dart';
import '../../../dashboard/presentation/controllers/dashboard_controller.dart';
import '../../../premium_catalog/presentation/controllers/premium_catalog_controller.dart';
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

  // App Premium form (Reseller: Modal Supplier vs Harga Jual)
  final _appNameCtrl = TextEditingController();
  final _durationCtrl = TextEditingController();
  final _modalCtrl = TextEditingController();
  final _nominalCtrl = TextEditingController();
  final _appNotesCtrl = TextEditingController();

  DateTime _saleDate = DateTime.now();
  bool _saving = false;

  @override
  void dispose() {
    _robloxUserCtrl.dispose();
    _robuxQtyCtrl.dispose();
    _appNameCtrl.dispose();
    _durationCtrl.dispose();
    _modalCtrl.dispose();
    _nominalCtrl.dispose();
    _appNotesCtrl.dispose();
    super.dispose();
  }

  void _applyCatalogProduct(PremiumAppProduct product) {
    UiFeedback.click();
    setState(() {
      _appNameCtrl.text = product.appName;
      _durationCtrl.text = product.durationLabel;
      _modalCtrl.text = product.buyPrice > 0 ? product.buyPrice.toString() : '';
      _nominalCtrl.text = product.sellPrice.toString();
      _appNotesCtrl.text = product.notes ?? '';
    });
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
    final modal = CurrencyFormatter.parseInt(_modalCtrl.text);
    final nominal = CurrencyFormatter.parseInt(_nominalCtrl.text);

    if (appName.isEmpty || duration.isEmpty || nominal <= 0) {
      await DarkAlertDialog.showMessage(
        context,
        title: 'Data Belum Lengkap',
        message: 'Isi Nama Aplikasi, Durasi, dan Harga Jual (Pembayaran).',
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
            costAmount: modal,
            saleDate: _saleDate,
            notes: _appNotesCtrl.text,
          );
      if (!mounted) return;
      _appNameCtrl.clear();
      _durationCtrl.clear();
      _modalCtrl.clear();
      _nominalCtrl.clear();
      _appNotesCtrl.clear();
      setState(() => _saleDate = DateTime.now());
      final profit = nominal - modal;
      await DarkAlertDialog.showMessage(
        context,
        title: 'Penjualan App Premium Tercatat!',
        message:
            '$appName ($duration) sebesar ${CurrencyFormatter.rupiah(nominal)} (Laba ${CurrencyFormatter.rupiah(profit, showPlus: true)}) berhasil masuk ke riwayat.',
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
    final catalog = ref.watch(premiumCatalogProvider).valueOrNull ?? [];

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

    final appModal = CurrencyFormatter.parseInt(_modalCtrl.text);
    final appSell = CurrencyFormatter.parseInt(_nominalCtrl.text);
    final appProfit = appSell - appModal;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: ListView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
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
                      color: context.surfaceCard,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: context.subtleBorder),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          LucideIcons.history,
                          size: 14,
                          color: context.accentText,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Riwayat',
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
                            borderColor: context.accentBorder,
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
                                          ? context.textPrimary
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
                                          ? context.accentText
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
                          // Quick Reseller Catalog Picker
                          SurfaceCard(
                            borderColor: context.accentBorder,
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      'Pilih Cepat dari Katalog',
                                      style: AppTypography.cardHeading,
                                    ),
                                    GestureDetector(
                                      onTap:
                                          () => context.push(
                                            AppRoutes.premiumCatalog,
                                          ),
                                      child: Text(
                                        'Kelola Katalog →',
                                        style: AppTypography.caption.copyWith(
                                          color: context.accentText,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                if (catalog.isEmpty)
                                  const Text(
                                    'Belum ada produk di katalog reseller. Klik "Kelola Katalog" untuk menyimpan daftar harga modal & jual Anda.',
                                    style: AppTypography.micro,
                                  )
                                else
                                  SizedBox(
                                    height: 54,
                                    child: ListView.separated(
                                      scrollDirection: Axis.horizontal,
                                      itemCount: catalog.length,
                                      separatorBuilder:
                                          (_, __) => const SizedBox(width: 8),
                                      itemBuilder: (context, idx) {
                                        final p = catalog[idx];
                                        return GestureDetector(
                                          onTap: () => _applyCatalogProduct(p),
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 12,
                                              vertical: 7,
                                            ),
                                            decoration: BoxDecoration(
                                              color: context.surfaceInput,
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              border: Border.all(
                                                color: context.accentBorder,
                                              ),
                                            ),
                                            child: Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  '${p.appName} • ${p.durationLabel}',
                                                  style: AppTypography.micro
                                                      .copyWith(
                                                        color:
                                                            context.textPrimary,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                      ),
                                                ),
                                                Text(
                                                  CurrencyFormatter.rupiah(
                                                    p.sellPrice,
                                                  ),
                                                  style: AppTypography.micro
                                                      .copyWith(
                                                        color:
                                                            context.accentText,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                      ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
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
                                Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const Text(
                                            'Modal Supplier',
                                            style: AppTypography.label,
                                          ),
                                          const SizedBox(height: 6),
                                          TextField(
                                            controller: _modalCtrl,
                                            keyboardType: TextInputType.number,
                                            onChanged: (_) => setState(() {}),
                                            style: AppTypography.bodyMedium,
                                            decoration: const InputDecoration(
                                              hintText: 'Rp 0',
                                              prefixText: 'Rp ',
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const Text(
                                            'Harga Jual *',
                                            style: AppTypography.label,
                                          ),
                                          const SizedBox(height: 6),
                                          TextField(
                                            controller: _nominalCtrl,
                                            keyboardType: TextInputType.number,
                                            onChanged: (_) => setState(() {}),
                                            style: AppTypography.bodyMedium
                                                .copyWith(
                                                  color: context.accentText,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                            decoration: const InputDecoration(
                                              hintText: 'Rp 0',
                                              prefixText: 'Rp ',
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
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
                                  'Catatan / Email Pelanggan (Opsional)',
                                  style: AppTypography.label,
                                ),
                                const SizedBox(height: 6),
                                TextField(
                                  controller: _appNotesCtrl,
                                  style: AppTypography.bodyMedium,
                                  decoration: const InputDecoration(
                                    hintText: 'Contoh: Akun sharing / garansi',
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),
                          SurfaceCard(
                            borderColor: context.accentBorder,
                            child: Column(
                              children: [
                                _SummaryLine(
                                  label: 'Modal Supplier',
                                  value: CurrencyFormatter.rupiah(appModal),
                                ),
                                const SizedBox(height: 8),
                                _SummaryLine(
                                  label: 'Harga Jual',
                                  value: CurrencyFormatter.rupiah(appSell),
                                ),
                                const SizedBox(height: 8),
                                _SummaryLine(
                                  label: 'Laba Bersih Reseller',
                                  value: CurrencyFormatter.rupiah(
                                    appProfit,
                                    showPlus: true,
                                  ),
                                  valueColor:
                                      appProfit >= 0
                                          ? context.accentText
                                          : AppColors.dangerText,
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
          decoration:
              selected
                  ? context.accentFillDecoration(borderRadius: 16)
                  : BoxDecoration(borderRadius: BorderRadius.circular(16)),
          alignment: Alignment.center,
          child: Text(
            label,
            style: AppTypography.label.copyWith(
              color: selected ? context.onAccent : context.textSecondary,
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
          color: context.surfaceInput,
          borderRadius: BorderRadius.circular(11),
          border: Border.all(color: context.subtleBorder),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(value, style: AppTypography.bodyMedium),
            Icon(LucideIcons.calendar, size: 16, color: context.accentText),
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
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Row(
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
    );
  }
}

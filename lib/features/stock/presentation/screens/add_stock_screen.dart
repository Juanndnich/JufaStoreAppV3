import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_theme_ext.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/dark_alert_dialog.dart';
import '../../../../core/widgets/primary_lime_button.dart';
import '../../../../core/widgets/surface_card.dart';
import '../../../dashboard/presentation/controllers/dashboard_controller.dart';
import '../../data/stock_repository.dart';
import '../../domain/stock_batch_model.dart';

class AddStockScreen extends ConsumerStatefulWidget {
  const AddStockScreen({super.key});

  @override
  ConsumerState<AddStockScreen> createState() => _AddStockScreenState();
}

class _AddStockScreenState extends ConsumerState<AddStockScreen> {
  int _mode = 0; // 0: Beli Stock Baru, 1: Input Sisa Robux
  FundingSource _funding = FundingSource.personal;

  final _sourceCtrl = TextEditingController();
  final _robuxCtrl = TextEditingController();
  final _rateCtrl = TextEditingController();
  final _totalMoneyCtrl = TextEditingController();
  final _personalMoneyCtrl = TextEditingController();
  final _loanMoneyCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  DateTime _purchaseDate = DateTime.now();
  DateTime _loanDate = DateTime.now();
  DateTime _dueDate = DateTime.now().add(const Duration(days: 14));
  bool _saving = false;

  @override
  void dispose() {
    _sourceCtrl.dispose();
    _robuxCtrl.dispose();
    _rateCtrl.dispose();
    _totalMoneyCtrl.dispose();
    _personalMoneyCtrl.dispose();
    _loanMoneyCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  void _syncTotalFromRobuxRate() {
    final robux = CurrencyFormatter.parseInt(_robuxCtrl.text);
    final rate = CurrencyFormatter.parseDouble(_rateCtrl.text);
    if (robux > 0 && rate > 0 && _funding != FundingSource.combined) {
      final total = (robux * rate).round();
      _totalMoneyCtrl.text = total.toString();
    }
    setState(() {});
  }

  Future<void> _pickDate({
    required DateTime initial,
    required ValueChanged<DateTime> onSelected,
  }) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null && mounted) {
      setState(() => onSelected(picked));
    }
  }

  Future<void> _save() async {
    final isRemainder = _mode == 1;
    final robux = CurrencyFormatter.parseInt(_robuxCtrl.text);
    final rate = CurrencyFormatter.parseDouble(_rateCtrl.text);
    final sourceName =
        isRemainder ? 'Sisa Stock Sebelumnya' : _sourceCtrl.text.trim();

    if (!isRemainder && sourceName.isEmpty) {
      await DarkAlertDialog.showMessage(
        context,
        title: 'Tempat Membeli Wajib Diisi',
        message: 'Masukkan nama supplier atau tempat membeli Robux.',
        tone: AlertTone.warning,
      );
      return;
    }
    if (robux <= 0 || rate <= 0) {
      await DarkAlertDialog.showMessage(
        context,
        title: 'Jumlah & Rate Wajib Diisi',
        message: 'Masukkan jumlah Robux dan rate beli yang valid.',
        tone: AlertTone.warning,
      );
      return;
    }

    int totalCost = (robux * rate).round();
    int personalAmt = 0;
    int loanAmt = 0;

    if (!isRemainder) {
      if (_funding == FundingSource.combined) {
        personalAmt = CurrencyFormatter.parseInt(_personalMoneyCtrl.text);
        loanAmt = CurrencyFormatter.parseInt(_loanMoneyCtrl.text);
        if (personalAmt <= 0 || loanAmt <= 0) {
          await DarkAlertDialog.showMessage(
            context,
            title: 'Rincian Dana Gabungan Kosong',
            message: 'Isi nominal Uang Pribadi dan Uang Pinjaman.',
            tone: AlertTone.warning,
          );
          return;
        }
        totalCost = personalAmt + loanAmt;
      } else {
        final typedTotal = CurrencyFormatter.parseInt(_totalMoneyCtrl.text);
        if (typedTotal > 0) totalCost = typedTotal;
        if (_funding == FundingSource.personal) {
          personalAmt = totalCost;
        } else {
          loanAmt = totalCost;
        }
      }
    } else {
      if (_funding == FundingSource.personal) {
        personalAmt = totalCost;
      } else if (_funding == FundingSource.loan) {
        loanAmt = totalCost;
      } else {
        personalAmt = CurrencyFormatter.parseInt(_personalMoneyCtrl.text);
        loanAmt = CurrencyFormatter.parseInt(_loanMoneyCtrl.text);
        if (personalAmt <= 0 || loanAmt <= 0) {
          await DarkAlertDialog.showMessage(
            context,
            title: 'Rincian Dana Gabungan Kosong',
            message: 'Isi nominal Uang Pribadi dan Uang Pinjaman.',
            tone: AlertTone.warning,
          );
          return;
        }
        totalCost = personalAmt + loanAmt;
      }
    }

    if (_funding != FundingSource.personal) {
      final loanDay = DateTime(_loanDate.year, _loanDate.month, _loanDate.day);
      final dueDay = DateTime(_dueDate.year, _dueDate.month, _dueDate.day);
      if (dueDay.isBefore(loanDay)) {
        await DarkAlertDialog.showMessage(
          context,
          title: 'Tanggal Jatuh Tempo Tidak Valid',
          message: 'Tanggal jatuh tempo tidak boleh lebih awal dari tanggal pinjam.',
          tone: AlertTone.warning,
        );
        return;
      }
    }

    // Keep buyRate synchronized with actual totalCost / robux for accurate FIFO
    final effectiveBuyRate = totalCost > 0 ? totalCost / robux : rate;

    setState(() => _saving = true);
    try {
      await ref
          .read(stockRepositoryProvider)
          .addNewBatch(
            sourceName: sourceName,
            robuxAmount: robux,
            buyRate: effectiveBuyRate,
            totalCost: totalCost,
            fundingSource: _funding,
            personalAmount: personalAmt,
            loanAmount: loanAmt,
            purchaseDate: _purchaseDate,
            loanDate: _funding == FundingSource.personal ? null : _loanDate,
            dueDate: _funding == FundingSource.personal ? null : _dueDate,
            notes: _notesCtrl.text,
            isRemainderInput: isRemainder,
          );
      if (!mounted) return;
      await DarkAlertDialog.showMessage(
        context,
        title: 'Stock Berhasil Disimpan',
        message:
            '${CurrencyFormatter.robux(robux)} telah ditambahkan ke daftar stock aktif.',
        tone: AlertTone.success,
      );
      if (mounted) context.pop();
    } catch (e) {
      if (!mounted) return;
      await DarkAlertDialog.showMessage(
        context,
        title: 'Gagal Menyimpan Stock',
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
    final robux = CurrencyFormatter.parseInt(_robuxCtrl.text);
    final rate = CurrencyFormatter.parseDouble(_rateCtrl.text);
    final estModal = (robux * rate).round();
    final estProfit = sellRate > 0 ? ((sellRate - rate) * robux).round() : 0;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft, size: 20),
          onPressed: () => context.pop(),
        ),
        title: const Text('Tambah Stock Robux'),
      ),
      body: SafeArea(
        child: ListView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            // Mode Switcher: Beli Stock Baru | Input Sisa Robux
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
                  _ModeTab(
                    label: 'Beli Stock Baru',
                    selected: _mode == 0,
                    onTap: () => setState(() => _mode = 0),
                  ),
                  _ModeTab(
                    label: 'Input Sisa Robux',
                    selected: _mode == 1,
                    onTap: () => setState(() => _mode = 1),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_mode == 0) ...[
                    const Text(
                      'Tempat Membeli Robux *',
                      style: AppTypography.label,
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _sourceCtrl,
                      style: AppTypography.bodyMedium,
                      decoration: const InputDecoration(
                        hintText: 'Contoh: TokoRbx Official',
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _mode == 1
                                  ? 'Jumlah Robux Tersisa *'
                                  : 'Jumlah Robux *',
                              style: AppTypography.label,
                            ),
                            const SizedBox(height: 6),
                            TextField(
                              controller: _robuxCtrl,
                              keyboardType: TextInputType.number,
                              onChanged: (_) => _syncTotalFromRobuxRate(),
                              style: AppTypography.bodyMedium,
                              decoration: const InputDecoration(
                                hintText: '10000',
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _mode == 1 ? 'Rate Terakhir *' : 'Rate Beli *',
                              style: AppTypography.label,
                            ),
                            const SizedBox(height: 6),
                            TextField(
                              controller: _rateCtrl,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              onChanged: (_) => _syncTotalFromRobuxRate(),
                              style: AppTypography.bodyMedium,
                              decoration: const InputDecoration(
                                hintText: 'Rp / R\$',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (_mode == 0 && _funding != FundingSource.combined) ...[
                    const Text(
                      'Total Uang Dikeluarkan *',
                      style: AppTypography.label,
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _totalMoneyCtrl,
                      keyboardType: TextInputType.number,
                      style: AppTypography.bodyMedium,
                      decoration: const InputDecoration(hintText: 'Rp 0'),
                    ),
                    const SizedBox(height: 12),
                  ],
                  Text(
                    _mode == 1 ? 'Tanggal Pencatatan' : 'Tanggal Pembelian *',
                    style: AppTypography.label,
                  ),
                  const SizedBox(height: 6),
                  _DateField(
                    value: DateFormatter.shortDate(_purchaseDate),
                    onTap:
                        () => _pickDate(
                          initial: _purchaseDate,
                          onSelected: (d) => _purchaseDate = d,
                        ),
                  ),
                  const SizedBox(height: 12),
                  const Text('Sumber Dana *', style: AppTypography.label),
                  const SizedBox(height: 6),
                  Row(
                    children:
                        FundingSource.values.map((src) {
                          final active = _funding == src;
                          return Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(
                                right: src == FundingSource.combined ? 0 : 8,
                              ),
                              child: GestureDetector(
                                onTap: () => setState(() => _funding = src),
                                child: AnimatedContainer(
                                  duration: AppMotion.microPress,
                                  height: 38,
                                  decoration: BoxDecoration(
                                    color:
                                        active
                                            ? context.accentBg
                                            : context.surfaceInput,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color:
                                          active
                                              ? context.accent
                                              : context.subtleBorder,
                                    ),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    src == FundingSource.combined
                                        ? 'Gabungan'
                                        : src.label,
                                    style: AppTypography.micro.copyWith(
                                      color:
                                          active
                                              ? context.accentText
                                              : context.textSecondary,
                                      fontWeight:
                                          active
                                              ? FontWeight.w600
                                              : FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                  ),
                  if (_funding == FundingSource.combined) ...[
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Uang Pribadi *',
                                style: AppTypography.label,
                              ),
                              const SizedBox(height: 6),
                              TextField(
                                controller: _personalMoneyCtrl,
                                keyboardType: TextInputType.number,
                                style: AppTypography.bodyMedium,
                                decoration: const InputDecoration(
                                  hintText: 'Rp 0',
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Uang Pinjaman *',
                                style: AppTypography.label,
                              ),
                              const SizedBox(height: 6),
                              TextField(
                                controller: _loanMoneyCtrl,
                                keyboardType: TextInputType.number,
                                style: AppTypography.bodyMedium,
                                decoration: const InputDecoration(
                                  hintText: 'Rp 0',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (_funding == FundingSource.loan ||
                      _funding == FundingSource.combined) ...[
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Tanggal Pinjam *',
                                style: AppTypography.label,
                              ),
                              const SizedBox(height: 6),
                              _DateField(
                                value: DateFormatter.shortDate(_loanDate),
                                onTap:
                                    () => _pickDate(
                                      initial: _loanDate,
                                      onSelected: (d) => _loanDate = d,
                                    ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Jatuh Tempo *',
                                style: AppTypography.label,
                              ),
                              const SizedBox(height: 6),
                              _DateField(
                                value: DateFormatter.shortDate(_dueDate),
                                accentColor: AppColors.warningText,
                                onTap:
                                    () => _pickDate(
                                      initial: _dueDate,
                                      onSelected: (d) => _dueDate = d,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 12),
                  const Text('Catatan (Opsional)', style: AppTypography.label),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _notesCtrl,
                    style: AppTypography.bodyMedium,
                    decoration: const InputDecoration(
                      hintText: 'Contoh: Beli via grup / sisa stock lama',
                    ),
                  ),
                ],
              ),
            ),
            if (_mode == 1) ...[
              const SizedBox(height: 14),
              SurfaceCard(
                borderColor: context.accentBorder,
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Estimasi Nilai Modal',
                          style: AppTypography.label,
                        ),
                        Text(
                          CurrencyFormatter.rupiah(estModal),
                          style: AppTypography.bodyMedium.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            sellRate > 0
                                ? 'Estimasi Profit (Rate ${CurrencyFormatter.rupiah(sellRate)})'
                                : 'Estimasi Profit (Atur Rate Jual dulu)',
                            style: AppTypography.label,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          CurrencyFormatter.rupiah(estProfit, showPlus: true),
                          style: AppTypography.bodyMedium.copyWith(
                            color:
                                estProfit >= 0
                                    ? context.accentText
                                    : AppColors.dangerText,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 18),
            PrimaryLimeButton(
              label: _mode == 1 ? 'Simpan Sisa Stock' : 'Simpan Stock',
              isLoading: _saving,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}

class _ModeTab extends StatelessWidget {
  const _ModeTab({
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

class _DateField extends StatelessWidget {
  const _DateField({required this.value, required this.onTap, this.accentColor});

  final String value;
  final VoidCallback onTap;
  final Color? accentColor;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: context.surfaceInput,
          borderRadius: BorderRadius.circular(11),
          border: Border.all(color: context.subtleBorder),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                value,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.bodyMedium,
              ),
            ),
            Icon(
              LucideIcons.calendar,
              size: 16,
              color: accentColor ?? context.accentText,
            ),
          ],
        ),
      ),
    );
  }
}

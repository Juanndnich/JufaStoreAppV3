import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_ext.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/dark_alert_dialog.dart';
import '../../../../core/widgets/micro_badge.dart';
import '../../../../core/widgets/primary_lime_button.dart';
import '../../../../core/widgets/surface_card.dart';
import '../../data/stock_repository.dart';
import '../../domain/stock_batch_model.dart';
import '../controllers/stock_controller.dart';

class StockBatchDetailScreen extends ConsumerWidget {
  const StockBatchDetailScreen({super.key, required this.batchId});

  final int batchId;

  Future<void> _showQuickPersonalUsage(
    BuildContext context,
    WidgetRef ref,
    int maxRobux,
  ) async {
    final amountCtrl = TextEditingController();
    final purposeCtrl = TextEditingController();
    try {
      final submitted = await showDialog<bool>(
        context: context,
        builder: (ctx) {
          return AlertDialog(
            backgroundColor: ctx.surfaceCard,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: BorderSide(color: ctx.subtleBorder),
            ),
            title: const Text(
              'Pakai Robux Pribadi',
              style: AppTypography.cardHeading,
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Sisa batch: ${CurrencyFormatter.robux(maxRobux)} (dipotong secara FIFO)',
                  style: AppTypography.micro,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: amountCtrl,
                  keyboardType: TextInputType.number,
                  style: AppTypography.bodyMedium,
                  decoration: const InputDecoration(hintText: 'Nominal Robux *'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: purposeCtrl,
                  style: AppTypography.bodyMedium,
                  decoration: const InputDecoration(
                    hintText: 'Tujuan penggunaan *',
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: const Text('Batal'),
              ),
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                child: Text(
                  'Potong Stock',
                  style: TextStyle(color: ctx.accentText),
                ),
              ),
            ],
          );
        },
      );
      if (submitted != true || !context.mounted) return;
      final qty = CurrencyFormatter.parseInt(amountCtrl.text);
      final purpose = purposeCtrl.text.trim();
      if (qty <= 0 || purpose.isEmpty) {
        await DarkAlertDialog.showMessage(
          context,
          title: 'Data Belum Lengkap',
          message: 'Masukkan nominal Robux dan tujuan penggunaan pribadi.',
          tone: AlertTone.warning,
        );
        return;
      }
      try {
        await ref
            .read(stockRepositoryProvider)
            .recordPersonalUsage(
              robuxAmount: qty,
              purpose: purpose,
              usageDate: DateTime.now(),
            );
        if (!context.mounted) return;
        await DarkAlertDialog.showMessage(
          context,
          title: 'Penggunaan Tercatat',
          message:
              '${CurrencyFormatter.robux(qty)} dipotong dari stock aktif secara FIFO.',
          tone: AlertTone.success,
        );
      } catch (e) {
        if (!context.mounted) return;
        await DarkAlertDialog.showMessage(
          context,
          title: 'Gagal Memotong Stock',
          message: e.toString().replaceFirst('Bad state: ', ''),
          tone: AlertTone.danger,
        );
      }
    } finally {
      amountCtrl.dispose();
      purposeCtrl.dispose();
    }
  }

  Future<void> _showEditBatchSheet(
    BuildContext context,
    WidgetRef ref,
    StockBatche batch,
  ) async {
    final sourceCtrl = TextEditingController(text: batch.sourceName);
    final notesCtrl = TextEditingController(text: batch.notes ?? '');
    DateTime? loanDate = batch.loanDate;
    DateTime? dueDate = batch.dueDate;
    final hasLoan = batch.loanAmount > 0;

    try {
      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        backgroundColor: context.surfaceCard,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        builder: (ctx) {
          return StatefulBuilder(
            builder: (ctx, setSheetState) {
              return Padding(
                padding: EdgeInsets.fromLTRB(
                  20,
                  18,
                  20,
                  24 + MediaQuery.viewInsetsOf(ctx).bottom,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Edit Detail Batch Stock',
                      style: AppTypography.cardHeading,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Sumber / Supplier *',
                      style: AppTypography.label,
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: sourceCtrl,
                      style: AppTypography.bodyMedium,
                      decoration: const InputDecoration(
                        hintText: 'Nama supplier / sumber',
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text('Catatan (Opsional)', style: AppTypography.label),
                    const SizedBox(height: 6),
                    TextField(
                      controller: notesCtrl,
                      style: AppTypography.bodyMedium,
                      decoration: const InputDecoration(
                        hintText: 'Catatan batch...',
                      ),
                    ),
                    if (hasLoan) ...[
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () async {
                                final p = await showDatePicker(
                                  context: ctx,
                                  initialDate: loanDate ?? DateTime.now(),
                                  firstDate: DateTime(2020),
                                  lastDate: DateTime(2035),
                                );
                                if (p != null) {
                                  setSheetState(() => loanDate = p);
                                }
                              },
                              icon: const Icon(LucideIcons.calendar, size: 14),
                              label: Text(
                                loanDate != null
                                    ? 'Pinjam: ${DateFormatter.shortDate(loanDate!)}'
                                    : 'Tgl Pinjam',
                                style: AppTypography.micro,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () async {
                                final p = await showDatePicker(
                                  context: ctx,
                                  initialDate: dueDate ?? DateTime.now(),
                                  firstDate: DateTime(2020),
                                  lastDate: DateTime(2035),
                                );
                                if (p != null) {
                                  setSheetState(() => dueDate = p);
                                }
                              },
                              icon: const Icon(LucideIcons.calendar, size: 14),
                              label: Text(
                                dueDate != null
                                    ? 'Tempo: ${DateFormatter.shortDate(dueDate!)}'
                                    : 'Jatuh Tempo',
                                style: AppTypography.micro,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 16),
                    PrimaryLimeButton(
                      label: 'Simpan Perubahan',
                      onPressed: () async {
                        final src = sourceCtrl.text.trim();
                        if (src.isEmpty) return;
                        await ref
                            .read(stockRepositoryProvider)
                            .updateBatchDetails(
                              batch: batch,
                              sourceName: src,
                              notes: notesCtrl.text,
                              loanDate: loanDate,
                              dueDate: dueDate,
                            );
                        if (ctx.mounted) Navigator.of(ctx).pop();
                      },
                    ),
                  ],
                ),
              );
            },
          );
        },
      );
    } finally {
      sourceCtrl.dispose();
      notesCtrl.dispose();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final batchAsync = ref.watch(stockBatchByIdProvider(batchId));
    final currentBatch = batchAsync.valueOrNull;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft, size: 20),
          onPressed: () => context.pop(),
        ),
        title: const Text('Detail Batch Stock'),
        actions: [
          if (currentBatch != null)
            IconButton(
              icon: const Icon(LucideIcons.pencil, size: 18),
              tooltip: 'Edit Batch',
              onPressed: () => _showEditBatchSheet(context, ref, currentBatch),
            ),
        ],
      ),
      body: batchAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (batch) {
          if (batch == null) {
            return const Center(child: Text('Batch tidak ditemukan'));
          }

          final funding = FundingSource.fromKey(batch.fundingSource);
          final progress =
              batch.initialRobux > 0
                  ? (batch.remainingRobux / batch.initialRobux).clamp(0.0, 1.0)
                  : 0.0;
          final soldCost = (batch.soldRobux * batch.buyRate).round();
          final profit = batch.revenueGenerated - soldCost;
          final hasLoan = batch.loanAmount > 0;

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
            children: [
              SurfaceCard(
                borderColor: context.accentBorder,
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
                              Text(
                                batch.sourceName,
                                style: AppTypography.cardHeading.copyWith(
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Dibeli ${DateFormatter.shortDate(batch.purchaseDate)}  |  Rate ${CurrencyFormatter.rupiah(batch.buyRate)} / R\$',
                                style: AppTypography.micro,
                              ),
                            ],
                          ),
                        ),
                        MicroBadge(
                          label: funding.label,
                          tone: MicroBadgeTone.neutral,
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Sisa Stock Aktif',
                          style: AppTypography.label,
                        ),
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
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 8,
                        backgroundColor: context.surfaceInput,
                        color: context.accent,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: _StatBox(
                            label: 'Terjual',
                            value: CurrencyFormatter.robux(batch.soldRobux),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _StatBox(
                            label: 'Pribadi',
                            value: CurrencyFormatter.robux(
                              batch.personalUsedRobux,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _StatBox(
                            label: 'Profit',
                            value: CurrencyFormatter.rupiah(
                              profit,
                              showPlus: true,
                            ),
                            valueColor:
                                profit >= 0
                                    ? context.accentText
                                    : AppColors.dangerText,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              SurfaceCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Rincian Modal & Pinjaman',
                          style: AppTypography.cardHeading,
                        ),
                        if (hasLoan)
                          MicroBadge(
                            label: batch.isLoanPaid ? 'Lunas' : 'Belum Lunas',
                            tone:
                                batch.isLoanPaid
                                    ? MicroBadgeTone.lime
                                    : MicroBadgeTone.warning,
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _DetailRow(
                      label: 'Total Modal Batch',
                      value: CurrencyFormatter.rupiah(batch.totalCost),
                    ),
                    if (batch.personalAmount > 0)
                      _DetailRow(
                        label: 'Dana Pribadi',
                        value: CurrencyFormatter.rupiah(batch.personalAmount),
                      ),
                    if (hasLoan) ...[
                      _DetailRow(
                        label: 'Dana Pinjaman',
                        value: CurrencyFormatter.rupiah(batch.loanAmount),
                        valueColor: context.accentText,
                      ),
                      if (batch.loanDate != null)
                        _DetailRow(
                          label: 'Tanggal Pinjam',
                          value: DateFormatter.shortDate(batch.loanDate!),
                        ),
                      if (batch.dueDate != null)
                        _DetailRow(
                          label: 'Jatuh Tempo',
                          value:
                              '${DateFormatter.shortDate(batch.dueDate!)} (${DateFormatter.relativeDue(batch.dueDate!)})',
                          valueColor:
                              batch.isLoanPaid
                                  ? context.accentText
                                  : AppColors.warningText,
                        ),
                    ],
                    if (batch.notes != null && batch.notes!.isNotEmpty)
                      _DetailRow(label: 'Catatan', value: batch.notes!),
                    if (hasLoan && !batch.isLoanPaid) ...[
                      const SizedBox(height: 10),
                      PrimaryLimeButton(
                        label: 'Tandai Pinjaman Lunas',
                        height: 44,
                        onPressed: () async {
                          final ok = await DarkAlertDialog.showConfirm(
                            context,
                            title: 'Tandai Pinjaman Lunas?',
                            message:
                                'Status dana pinjaman ${CurrencyFormatter.rupiah(batch.loanAmount)} pada batch ${batch.sourceName} akan diubah menjadi Lunas.',
                            tone: AlertTone.warning,
                            confirmLabel: 'Ya, Tandai Lunas',
                          );
                          if (!ok || !context.mounted) return;
                          await ref
                              .read(stockRepositoryProvider)
                              .markLoanPaid(batch.id);
                          if (!context.mounted) return;
                          await DarkAlertDialog.showMessage(
                            context,
                            title: 'Pinjaman Lunas',
                            message:
                                'Status pinjaman batch berhasil ditandai Lunas.',
                            tone: AlertTone.success,
                          );
                        },
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 44,
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          backgroundColor: context.surfaceCard,
                          foregroundColor: context.textPrimary,
                          side: BorderSide(color: context.subtleBorder),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed:
                            batch.remainingRobux > 0
                                ? () => _showQuickPersonalUsage(
                                  context,
                                  ref,
                                  batch.remainingRobux,
                                )
                                : () => context.pop(),
                        child: Text(
                          batch.remainingRobux > 0
                              ? 'Pakai Pribadi'
                              : 'Kembali',
                          style: AppTypography.label.copyWith(
                            color: context.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: SizedBox(
                      height: 44,
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          backgroundColor: AppColors.dangerBg,
                          foregroundColor: AppColors.dangerText,
                          side: BorderSide(color: AppColors.dangerBorder),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () async {
                          final ok = await DarkAlertDialog.showConfirm(
                            context,
                            title: 'Hapus Batch Stock?',
                            message:
                                'Batch ${batch.sourceName} akan dihapus permanen dari database lokal.',
                            tone: AlertTone.danger,
                            confirmLabel: 'Ya, Hapus',
                          );
                          if (!ok || !context.mounted) return;
                          await ref
                              .read(stockRepositoryProvider)
                              .deleteBatch(batch.id);
                          if (context.mounted) context.pop();
                        },
                        child: Text(
                          'Hapus Batch',
                          style: AppTypography.label.copyWith(
                            color: AppColors.dangerText,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  const _StatBox({required this.label, required this.value, this.valueColor});

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: context.surfaceInput,
        borderRadius: BorderRadius.circular(11),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTypography.micro),
          const SizedBox(height: 3),
          Text(
            value,
            style: AppTypography.label.copyWith(
              color: valueColor ?? context.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value, this.valueColor});

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: context.surfaceInput,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTypography.label),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: AppTypography.label.copyWith(
                color: valueColor ?? context.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

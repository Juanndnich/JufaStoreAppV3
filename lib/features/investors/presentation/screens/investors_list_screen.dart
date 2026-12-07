import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_theme_ext.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/dark_alert_dialog.dart';
import '../../../../core/widgets/micro_badge.dart';
import '../../../../core/widgets/primary_lime_button.dart';
import '../../../../core/widgets/surface_card.dart';
import '../../data/investor_repository.dart';
import '../controllers/investor_controller.dart';

class InvestorsListScreen extends ConsumerWidget {
  const InvestorsListScreen({super.key});

  Future<void> _showRecordPayoutSheet(
    BuildContext context,
    WidgetRef ref,
    Investor inv,
  ) async {
    final amountCtrl = TextEditingController();
    final notesCtrl = TextEditingController();
    DateTime payoutDate = DateTime.now();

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
                    Text(
                      'Catat Bagi Hasil — ${inv.name}',
                      style: AppTypography.cardHeading,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Skema: ${inv.profitShareScheme}',
                      style: AppTypography.micro,
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: amountCtrl,
                      keyboardType: TextInputType.number,
                      autofocus: true,
                      style: AppTypography.bodyMedium,
                      decoration: const InputDecoration(
                        hintText: 'Nominal bagi hasil *',
                        prefixText: 'Rp ',
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: notesCtrl,
                      style: AppTypography.bodyMedium,
                      decoration: const InputDecoration(
                        hintText: 'Catatan (mis. Bagi hasil Des 2026)',
                      ),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: () async {
                        final p = await showDatePicker(
                          context: ctx,
                          initialDate: payoutDate,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2035),
                        );
                        if (p != null) {
                          setSheetState(() => payoutDate = p);
                        }
                      },
                      icon: const Icon(LucideIcons.calendar, size: 14),
                      label: Text(
                        'Tanggal: ${DateFormatter.shortDate(payoutDate)}',
                        style: AppTypography.micro,
                      ),
                    ),
                    const SizedBox(height: 16),
                    PrimaryLimeButton(
                      label: 'Simpan Pembayaran Bagi Hasil',
                      onPressed: () async {
                        final amt = CurrencyFormatter.parseInt(amountCtrl.text);
                        if (amt <= 0) return;
                        await ref
                            .read(investorRepositoryProvider)
                            .recordPayout(
                              investorId: inv.id,
                              amount: amt,
                              payoutDate: payoutDate,
                              notes: notesCtrl.text,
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
      amountCtrl.dispose();
      notesCtrl.dispose();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final investors = ref.watch(allInvestorsProvider).valueOrNull ?? [];
    final allPayouts = ref.watch(allInvestorPayoutsProvider).valueOrNull ?? [];
    final totalPayouts = ref.watch(totalInvestorPayoutsProvider);
    final activeCount = ref.watch(activeInvestorsCountProvider);
    final totalCapital = ref.watch(totalActiveInvestorCapitalProvider);
    final estShare = ref.watch(estimatedInvestorShareProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft, size: 20),
          onPressed: () => context.pop(),
        ),
        title: const Text('Investor & Pemodal'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: GestureDetector(
                onTap: () => context.push(AppRoutes.addInvestor),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: context.accentFillDecoration(borderRadius: 16),
                  child: Text(
                    '+ Tambah',
                    style: AppTypography.micro.copyWith(
                      color: context.onAccent,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            SurfaceCard(
              borderColor: context.accentBorder,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Total Modal Investor Aktif',
                    style: AppTypography.label,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    CurrencyFormatter.rupiah(totalCapital),
                    style: AppTypography.display.copyWith(
                      color: context.accentText,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Jumlah Investor',
                            style: AppTypography.micro,
                          ),
                          Text(
                            '$activeCount Investor Aktif',
                            style: AppTypography.bodyMedium.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Text(
                            'Estimasi Bagi Hasil',
                            style: AppTypography.micro,
                          ),
                          Text(
                            CurrencyFormatter.rupiah(estShare),
                            style: AppTypography.bodyMedium.copyWith(
                              color: context.accentText,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  if (totalPayouts > 0) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: context.surfaceInput,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Total Bagi Hasil Dibayarkan',
                            style: AppTypography.micro,
                          ),
                          Text(
                            CurrencyFormatter.rupiah(totalPayouts),
                            style: AppTypography.label.copyWith(
                              color: context.accentText,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Text('Daftar Investor', style: AppTypography.cardHeading),
            const SizedBox(height: 10),
            if (investors.isEmpty)
              SurfaceCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 28,
                ),
                child: const Column(
                  children: [
                    Icon(
                      LucideIcons.users,
                      size: 32,
                      color: AppColors.textMuted,
                    ),
                    SizedBox(height: 10),
                    Text(
                      'Belum Ada Data Investor',
                      style: AppTypography.cardHeading,
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Tekan "+ Tambah" di kanan atas untuk mencatat pemodal, nominal modal, dan skema bagi hasil.',
                      textAlign: TextAlign.center,
                      style: AppTypography.label,
                    ),
                  ],
                ),
              )
            else
              ...investors.asMap().entries.map((entry) {
                final idx = entry.key;
                final inv = entry.value;
                final invPayouts =
                    allPayouts.where((p) => p.investorId == inv.id).toList();
                final invPaidTotal = invPayouts.fold<int>(
                  0,
                  (sum, p) => sum + p.amount,
                );
                final due = inv.targetReturnDate;
                final now = DateTime.now();
                final today = DateTime(now.year, now.month, now.day);
                final dueDay =
                    due != null ? DateTime(due.year, due.month, due.day) : null;
                final daysLeft = dueDay?.difference(today).inDays;
                final isOverdue =
                    !inv.isReturned && daysLeft != null && daysLeft < 0;
                final isNearDue =
                    !inv.isReturned &&
                    daysLeft != null &&
                    daysLeft >= 0 &&
                    daysLeft <= 7;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: SurfaceCard(
                        borderColor:
                            isOverdue
                                ? AppColors.dangerBorder
                                : isNearDue
                                ? AppColors.warningBorder
                                : null,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        inv.name,
                                        style: AppTypography.cardHeading,
                                      ),
                                      Text(
                                        'Masuk ${DateFormatter.shortDate(inv.joinDate)}',
                                        style: AppTypography.micro,
                                      ),
                                    ],
                                  ),
                                ),
                                MicroBadge(
                                  label:
                                      inv.isReturned
                                          ? 'Lunas'
                                          : isOverdue
                                          ? 'Terlambat'
                                          : isNearDue
                                          ? 'Segera Tempo'
                                          : 'Aktif',
                                  tone:
                                      inv.isReturned
                                          ? MicroBadgeTone.neutral
                                          : isOverdue
                                          ? MicroBadgeTone.danger
                                          : isNearDue
                                          ? MicroBadgeTone.warning
                                          : MicroBadgeTone.lime,
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: context.surfaceInput,
                                borderRadius: BorderRadius.circular(11),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    CurrencyFormatter.rupiah(inv.capitalAmount),
                                    style: AppTypography.cardHeading.copyWith(
                                      color: context.accentText,
                                    ),
                                  ),
                                  Text(
                                    inv.profitShareScheme,
                                    style: AppTypography.label.copyWith(
                                      color: context.textPrimary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (due != null) ...[
                              const SizedBox(height: 8),
                              Text(
                                'Target: ${DateFormatter.shortDate(due)} (${DateFormatter.relativeDue(due)})',
                                style: AppTypography.micro.copyWith(
                                  color:
                                      isNearDue
                                          ? AppColors.warningText
                                          : AppColors.textSecondary,
                                ),
                              ),
                            ],
                            if (inv.notes != null && inv.notes!.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(inv.notes!, style: AppTypography.micro),
                            ],
                            if (invPayouts.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: context.surfaceInput,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'Riwayat Bagi Hasil (${invPayouts.length})',
                                          style: AppTypography.micro.copyWith(
                                            fontWeight: FontWeight.w600,
                                            color: context.textPrimary,
                                          ),
                                        ),
                                        Text(
                                          CurrencyFormatter.rupiah(
                                            invPaidTotal,
                                          ),
                                          style: AppTypography.micro.copyWith(
                                            color: context.accentText,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    ...invPayouts.take(3).map(
                                      (p) => Padding(
                                        padding: const EdgeInsets.only(
                                          bottom: 4,
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Expanded(
                                              child: Text(
                                                '${DateFormatter.shortDate(p.payoutDate)}${p.notes != null ? ' • ${p.notes}' : ''}',
                                                style: AppTypography.micro,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Text(
                                              CurrencyFormatter.rupiah(
                                                p.amount,
                                              ),
                                              style: AppTypography.micro
                                                  .copyWith(
                                                    color: context.textPrimary,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                            ),
                                            const SizedBox(width: 6),
                                            GestureDetector(
                                              onTap: () async {
                                                await ref
                                                    .read(
                                                      investorRepositoryProvider,
                                                    )
                                                    .deletePayout(p.id);
                                              },
                                              child: const Icon(
                                                LucideIcons.x,
                                                size: 13,
                                                color: AppColors.textMuted,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: SizedBox(
                                    height: 36,
                                    child: OutlinedButton(
                                      style: OutlinedButton.styleFrom(
                                        backgroundColor: context.surfaceInput,
                                        foregroundColor: context.textPrimary,
                                        side: BorderSide(
                                          color: context.subtleBorder,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                        ),
                                      ),
                                      onPressed:
                                          () => _showRecordPayoutSheet(
                                            context,
                                            ref,
                                            inv,
                                          ),
                                      child: Text(
                                        '+ Bagi Hasil',
                                        style: AppTypography.micro.copyWith(
                                          color: context.textPrimary,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                if (!inv.isReturned) ...[
                                  Expanded(
                                    child: SizedBox(
                                      height: 36,
                                      child: OutlinedButton(
                                        style: OutlinedButton.styleFrom(
                                          backgroundColor: context.accentBg,
                                          foregroundColor: context.accentText,
                                          side: BorderSide(
                                            color: context.accentBorder,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              10,
                                            ),
                                          ),
                                        ),
                                        onPressed: () async {
                                          final ok =
                                              await DarkAlertDialog.showConfirm(
                                                context,
                                                title: 'Tandai Modal Kembali?',
                                                message:
                                                    'Investor ${inv.name} (${CurrencyFormatter.rupiah(inv.capitalAmount)}) akan ditandai selesai/lunas.',
                                                tone: AlertTone.warning,
                                                confirmLabel: 'Ya, Lunas',
                                              );
                                          if (!ok || !context.mounted) return;
                                          await ref
                                              .read(investorRepositoryProvider)
                                              .markReturned(inv.id);
                                        },
                                        child: Text(
                                          'Tandai Lunas',
                                          style: AppTypography.micro.copyWith(
                                            color: context.accentText,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                ],
                                SizedBox(
                                  height: 36,
                                  child: OutlinedButton(
                                    style: OutlinedButton.styleFrom(
                                      backgroundColor: AppColors.dangerBg,
                                      foregroundColor: AppColors.dangerText,
                                      side: BorderSide(
                                        color: AppColors.dangerBorder,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                    ),
                                    onPressed: () async {
                                      final ok = await DarkAlertDialog.showConfirm(
                                        context,
                                        title: 'Hapus Investor?',
                                        message:
                                            'Data investor ${inv.name} akan dihapus permanen.',
                                        tone: AlertTone.danger,
                                        confirmLabel: 'Hapus',
                                      );
                                      if (!ok || !context.mounted) return;
                                      await ref
                                          .read(investorRepositoryProvider)
                                          .deleteInvestor(inv.id);
                                    },
                                    child: Text(
                                      'Hapus',
                                      style: AppTypography.micro.copyWith(
                                        color: AppColors.dangerText,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      )
                      .animate(delay: AppMotion.cardStagger * (idx % 6))
                      .fadeIn(duration: AppMotion.cardEntrance)
                      .slideY(begin: 0.05, end: 0),
                );
              }),
          ],
        ),
      ),
    );
  }
}

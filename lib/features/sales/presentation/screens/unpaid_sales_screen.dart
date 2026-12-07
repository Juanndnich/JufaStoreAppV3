import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/services/preferences_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_theme_ext.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/duration_parser.dart';
import '../../../../core/utils/ui_feedback.dart';
import '../../../../core/widgets/dark_alert_dialog.dart';
import '../../../../core/widgets/micro_badge.dart';
import '../../../../core/widgets/surface_card.dart';
import '../../data/sales_repository.dart';
import '../controllers/sales_controller.dart';

class UnpaidSalesScreen extends ConsumerWidget {
  const UnpaidSalesScreen({super.key});

  String _buildBillingMessage(String store, SalesTransaction sale) {
    final remaining = sale.totalPrice - sale.paidAmount;
    final dpInfo =
        sale.paidAmount > 0
            ? 'DP dibayar: ${CurrencyFormatter.rupiah(sale.paidAmount)}\n'
            : '';
    return 'Halo Kak! Pengingat pembayaran dari *$store*.\n\n'
        'Produk: *${sale.productName}*\n'
        'Tanggal: ${DateFormatter.shortDate(sale.saleDate)}\n'
        'Total: ${CurrencyFormatter.rupiah(sale.totalPrice)}\n'
        '$dpInfo'
        '*Sisa Tagihan: ${CurrencyFormatter.rupiah(remaining)}*\n\n'
        'Mohon konfirmasi jika sudah melakukan pelunasan ya Kak. Terima kasih!';
  }

  Future<void> _sendBilling(
    BuildContext context,
    WidgetRef ref,
    SalesTransaction sale,
  ) async {
    UiFeedback.click();
    final store = ref.read(preferencesServiceProvider).storeName;
    final msg = _buildBillingMessage(store, sale);
    final phone = sale.customerWhatsapp ?? '';

    if (phone.isNotEmpty) {
      final opened = await DurationParser.openWhatsappChat(
        phone: phone,
        message: msg,
      );
      if (!opened && context.mounted) {
        await Clipboard.setData(ClipboardData(text: msg));
        if (!context.mounted) return;
        await DarkAlertDialog.showMessage(
          context,
          title: 'Pesan Tagihan Disalin',
          message: 'Teks tagihan sudah disalin ke clipboard.',
          tone: AlertTone.info,
        );
      }
    } else {
      await Clipboard.setData(ClipboardData(text: msg));
      if (!context.mounted) return;
      await DarkAlertDialog.showMessage(
        context,
        title: 'Pesan Tagihan Disalin!',
        message:
            'Nomor WA pembeli belum diisi. Teks tagihan sudah disalin ke clipboard.',
        tone: AlertTone.success,
      );
    }
  }

  Future<void> _markPaid(
    BuildContext context,
    WidgetRef ref,
    SalesTransaction sale,
  ) async {
    final remaining = sale.totalPrice - sale.paidAmount;
    final ok = await DarkAlertDialog.showConfirm(
      context,
      title: 'Tandai Transaksi Lunas?',
      message:
          'Sisa tagihan ${CurrencyFormatter.rupiah(remaining)} untuk ${sale.productName} akan ditandai sudah lunas.',
      confirmLabel: 'Ya, Lunas',
      tone: AlertTone.success,
    );
    if (!ok || !context.mounted) return;
    await ref
        .read(salesRepositoryProvider)
        .markSalePaid(sale.id, sale.totalPrice);
    if (!context.mounted) return;
    await DarkAlertDialog.showMessage(
      context,
      title: 'Transaksi Lunas!',
      message: '${sale.productName} telah ditandai lunas.',
      tone: AlertTone.success,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unpaid = ref.watch(unpaidSalesProvider);
    final totalReceivables = ref.watch(totalUnpaidReceivablesProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft, size: 20),
          onPressed: () => context.pop(),
        ),
        title: const Text('Kasbon & Piutang'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: MicroBadge(
                label: '${unpaid.length} Belum Lunas',
                tone:
                    unpaid.isNotEmpty
                        ? MicroBadgeTone.warning
                        : MicroBadgeTone.lime,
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
              borderColor:
                  unpaid.isNotEmpty
                      ? AppColors.warningBorder
                      : context.accentBorder,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Total Piutang Belum Lunas',
                    style: AppTypography.label,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    CurrencyFormatter.rupiah(totalReceivables),
                    style: AppTypography.display.copyWith(
                      color:
                          totalReceivables > 0
                              ? AppColors.warningText
                              : context.accentText,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    unpaid.isEmpty
                        ? 'Semua transaksi penjualan sudah berstatus Lunas.'
                        : '${unpaid.length} transaksi kasbon / DP menunggu pelunasan.',
                    style: AppTypography.micro,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Text('Daftar Tagihan', style: AppTypography.cardHeading),
            const SizedBox(height: 10),
            if (unpaid.isEmpty)
              SurfaceCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 28,
                ),
                child: Column(
                  children: [
                    Icon(
                      LucideIcons.badgeCheck,
                      size: 32,
                      color: context.accentText,
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Tidak Ada Piutang',
                      style: AppTypography.cardHeading,
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Transaksi dengan status Kasbon / DP di halaman Catat Penjualan akan muncul di daftar ini.',
                      textAlign: TextAlign.center,
                      style: AppTypography.micro,
                    ),
                  ],
                ),
              )
            else
              ...unpaid.asMap().entries.map((entry) {
                final idx = entry.key;
                final sale = entry.value;
                final remaining = sale.totalPrice - sale.paidAmount;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: SurfaceCard(
                        onTap:
                            () => context.push(
                              '${AppRoutes.saleDetail}/${sale.id}',
                            ),
                        borderColor: AppColors.warningBorder,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    sale.productName,
                                    style: AppTypography.cardHeading,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                MicroBadge(
                                  label:
                                      sale.paidAmount > 0 ? 'DP' : 'Kasbon',
                                  tone: MicroBadgeTone.warning,
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${DateFormatter.shortDate(sale.saleDate)}${sale.robloxUsername != null ? '  |  ${sale.robloxUsername}' : ''}',
                              style: AppTypography.micro,
                            ),
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: context.surfaceInput,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Total / DP',
                                        style: AppTypography.micro,
                                      ),
                                      Text(
                                        '${CurrencyFormatter.rupiah(sale.totalPrice)} / ${CurrencyFormatter.rupiah(sale.paidAmount)}',
                                        style: AppTypography.micro.copyWith(
                                          color: context.textPrimary,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      const Text(
                                        'Sisa Tagihan',
                                        style: AppTypography.micro,
                                      ),
                                      Text(
                                        CurrencyFormatter.rupiah(remaining),
                                        style: AppTypography.cardHeading
                                            .copyWith(
                                              color: AppColors.warningText,
                                            ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: SizedBox(
                                    height: 36,
                                    child: OutlinedButton.icon(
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
                                      icon: const Icon(
                                        LucideIcons.messageCircle,
                                        size: 14,
                                      ),
                                      label: Text(
                                        'Tagih WA',
                                        style: AppTypography.micro.copyWith(
                                          color: context.textPrimary,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      onPressed:
                                          () => _sendBilling(
                                            context,
                                            ref,
                                            sale,
                                          ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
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
                                      onPressed:
                                          () => _markPaid(context, ref, sale),
                                      child: Text(
                                        'Tandai Lunas',
                                        style: AppTypography.micro.copyWith(
                                          color: context.accentText,
                                          fontWeight: FontWeight.w700,
                                        ),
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
                      .slideY(begin: 0.04, end: 0),
                );
              }),
          ],
        ),
      ),
    );
  }
}

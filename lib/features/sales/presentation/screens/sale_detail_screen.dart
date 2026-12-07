import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/services/preferences_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_ext.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/duration_parser.dart';
import '../../../../core/widgets/dark_alert_dialog.dart';
import '../../../../core/widgets/micro_badge.dart';
import '../../../../core/widgets/primary_lime_button.dart';
import '../../../../core/widgets/surface_card.dart';
import '../../data/sales_repository.dart';
import '../../domain/sale_transaction_model.dart';
import '../controllers/sales_controller.dart';

class SaleDetailScreen extends ConsumerWidget {
  const SaleDetailScreen({super.key, required this.saleId});

  final int saleId;

  String _buildReceiptText(String store, SalesTransaction sale, SaleType type) {
    final receipt =
        StringBuffer()
          ..writeln('*STRUK TRANSAKSI — $store*')
          ..writeln('------------------------')
          ..writeln('Produk : ${sale.productName}')
          ..writeln('Kategori : ${type.label}');
    if (sale.robloxUsername != null) {
      receipt.writeln('Akun Roblox : ${sale.robloxUsername}');
    }
    if (sale.robuxAmount != null) {
      receipt.writeln(
        'Jumlah : ${CurrencyFormatter.robux(sale.robuxAmount!)}',
      );
    }
    receipt
      ..writeln(
        'Total Bayar : ${CurrencyFormatter.rupiah(sale.totalPrice)}',
      )
      ..writeln('Tanggal : ${DateFormatter.dateTime(sale.saleDate)}')
      ..writeln('------------------------')
      ..writeln('Terima kasih telah berbelanja di $store!');
    return receipt.toString();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saleAsync = ref.watch(saleByIdProvider(saleId));

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft, size: 20),
          onPressed: () => context.pop(),
        ),
        title: const Text('Detail Transaksi'),
      ),
      body: saleAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (sale) {
          if (sale == null) {
            return const Center(child: Text('Transaksi tidak ditemukan'));
          }
          final type = SaleType.fromKey(sale.saleType);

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
                        Row(
                          children: [
                            MicroBadge(label: type.label),
                            if (sale.paymentStatus == 'unpaid' &&
                                sale.totalPrice > sale.paidAmount) ...[
                              const SizedBox(width: 6),
                              MicroBadge(
                                label:
                                    sale.paidAmount > 0
                                        ? 'DP • Sisa ${CurrencyFormatter.rupiah(sale.totalPrice - sale.paidAmount)}'
                                        : 'Kasbon',
                                tone: MicroBadgeTone.warning,
                              ),
                            ],
                          ],
                        ),
                        Text(
                          DateFormatter.shortDate(sale.saleDate),
                          style: AppTypography.micro,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(sale.productName, style: AppTypography.pageTitle),
                    const SizedBox(height: 6),
                    Text(
                      CurrencyFormatter.rupiah(sale.totalPrice),
                      style: AppTypography.display.copyWith(
                        color: context.accentText,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              SurfaceCard(
                child: Column(
                  children: [
                    _RowItem(label: 'Kategori', value: type.label),
                    if (sale.robloxUsername != null)
                      _RowItem(
                        label: 'Akun Roblox',
                        value: sale.robloxUsername!,
                      ),
                    if (sale.robuxAmount != null)
                      _RowItem(
                        label: 'Jumlah Robux',
                        value: CurrencyFormatter.robux(sale.robuxAmount!),
                      ),
                    if (sale.sellRate != null)
                      _RowItem(
                        label: 'Rate Jual',
                        value:
                            '${CurrencyFormatter.rupiah(sale.sellRate!)} / R\$',
                      ),
                    if (sale.durationLabel != null)
                      _RowItem(label: 'Durasi', value: sale.durationLabel!),
                    if (type == SaleType.robux || sale.costAmount > 0) ...[
                      _RowItem(
                        label:
                            type == SaleType.robux
                                ? 'Modal (FIFO)'
                                : 'Modal Supplier',
                        value: CurrencyFormatter.rupiah(sale.costAmount),
                      ),
                      _RowItem(
                        label: 'Keuntungan',
                        value: CurrencyFormatter.rupiah(
                          sale.profitAmount,
                          showPlus: true,
                        ),
                        valueColor:
                            sale.profitAmount >= 0
                                ? context.accentText
                                : AppColors.dangerText,
                      ),
                    ],
                    _RowItem(
                      label: 'Tanggal Transaksi',
                      value: DateFormatter.dateTime(sale.saleDate),
                    ),
                    _RowItem(
                      label: 'Status Pembayaran',
                      value:
                          sale.paymentStatus == 'unpaid' &&
                                  sale.totalPrice > sale.paidAmount
                              ? 'Belum Lunas (Sisa ${CurrencyFormatter.rupiah(sale.totalPrice - sale.paidAmount)})'
                              : 'Lunas',
                      valueColor:
                          sale.paymentStatus == 'unpaid' &&
                                  sale.totalPrice > sale.paidAmount
                              ? AppColors.warningText
                              : context.accentText,
                    ),
                    if (sale.customerWhatsapp != null &&
                        sale.customerWhatsapp!.isNotEmpty)
                      _RowItem(
                        label: 'WhatsApp Pelanggan',
                        value: sale.customerWhatsapp!,
                      ),
                    if (sale.expiryDate != null)
                      _RowItem(
                        label: 'Masa Aktif Berakhir',
                        value: DateFormatter.shortDate(sale.expiryDate!),
                        valueColor: AppColors.warningText,
                      ),
                    if (sale.notes != null && sale.notes!.isNotEmpty)
                      _RowItem(label: 'Catatan', value: sale.notes!),
                  ],
                ),
              ),
              if (sale.paymentStatus == 'unpaid' &&
                  sale.totalPrice > sale.paidAmount) ...[
                const SizedBox(height: 14),
                Row(
                  children: [
                    if (sale.customerWhatsapp != null &&
                        sale.customerWhatsapp!.isNotEmpty) ...[
                      Expanded(
                        child: SizedBox(
                          height: 44,
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              backgroundColor: AppColors.warningBg,
                              foregroundColor: AppColors.warningText,
                              side: BorderSide(color: AppColors.warningBorder),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            icon: const Icon(
                              LucideIcons.messageCircle,
                              size: 15,
                            ),
                            label: Text(
                              'Tagih WA',
                              style: AppTypography.label.copyWith(
                                color: AppColors.warningText,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            onPressed: () async {
                              final store =
                                  ref.read(preferencesServiceProvider).storeName;
                              final rem = sale.totalPrice - sale.paidAmount;
                              await DurationParser.openWhatsappChat(
                                phone: sale.customerWhatsapp!,
                                message:
                                    'Halo Kak! Pengingat pelunasan dari *$store* untuk *${sale.productName}*. Sisa tagihan: ${CurrencyFormatter.rupiah(rem)}. Terima kasih!',
                              );
                            },
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                    Expanded(
                      child: PrimaryLimeButton(
                        label: 'Tandai Lunas',
                        height: 44,
                        onPressed: () async {
                          final ok = await DarkAlertDialog.showConfirm(
                            context,
                            title: 'Tandai Transaksi Lunas?',
                            message:
                                'Sisa tagihan ${CurrencyFormatter.rupiah(sale.totalPrice - sale.paidAmount)} akan ditandai sudah lunas.',
                            confirmLabel: 'Ya, Lunas',
                            tone: AlertTone.success,
                          );
                          if (!ok || !context.mounted) return;
                          await ref
                              .read(salesRepositoryProvider)
                              .markSalePaid(sale.id, sale.totalPrice);
                        },
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 16),
              PrimaryLimeButton(
                label: 'Kirim Struk ke WhatsApp',
                icon: LucideIcons.share2,
                height: 46,
                onPressed: () async {
                  final store = ref.read(preferencesServiceProvider).storeName;
                  final receipt = _buildReceiptText(store, sale, type);
                  await SharePlus.instance.share(ShareParams(text: receipt));
                },
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 44,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    backgroundColor: context.accentBg,
                    foregroundColor: context.accentText,
                    side: BorderSide(color: context.accentBorder),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: Icon(
                    LucideIcons.copy,
                    size: 15,
                    color: context.accentText,
                  ),
                  label: Text(
                    'Salin Struk (1-Klik)',
                    style: AppTypography.label.copyWith(
                      color: context.accentText,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onPressed: () async {
                    final store =
                        ref.read(preferencesServiceProvider).storeName;
                    final receipt = _buildReceiptText(store, sale, type);
                    await Clipboard.setData(ClipboardData(text: receipt));
                    if (!context.mounted) return;
                    await DarkAlertDialog.showMessage(
                      context,
                      title: 'Struk Disalin!',
                      message:
                          'Teks struk siap ditempel ke chat WhatsApp pelanggan.',
                      tone: AlertTone.success,
                    );
                  },
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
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
                      title: 'Hapus Riwayat Transaksi?',
                      message:
                          type == SaleType.robux
                              ? 'Transaksi ${sale.productName} akan dihapus dan stock Robux yang terpotong akan dikembalikan otomatis ke batch sumber.'
                              : 'Transaksi ${sale.productName} akan dihapus dari riwayat penjualan.',
                      tone: AlertTone.danger,
                      confirmLabel: 'Ya, Hapus',
                    );
                    if (!ok || !context.mounted) return;
                    final restored = await ref
                        .read(salesRepositoryProvider)
                        .deleteSale(sale.id);
                    if (!context.mounted) return;
                    if (restored > 0) {
                      await DarkAlertDialog.showMessage(
                        context,
                        title: 'Transaksi Dihapus & Stock Pulih',
                        message:
                            '${CurrencyFormatter.robux(restored)} telah dikembalikan ke batch stock aktif.',
                        tone: AlertTone.success,
                      );
                    }
                    if (context.mounted) context.pop();
                  },
                  child: Text(
                    'Hapus Transaksi',
                    style: AppTypography.label.copyWith(
                      color: AppColors.dangerText,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _RowItem extends StatelessWidget {
  const _RowItem({
    required this.label,
    required this.value,
    this.valueColor,
  });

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

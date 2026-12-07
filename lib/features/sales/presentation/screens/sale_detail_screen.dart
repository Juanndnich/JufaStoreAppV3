import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../core/services/preferences_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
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
                borderColor: AppColors.limeBorder,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        MicroBadge(label: type.label),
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
                        color: AppColors.accentLime,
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
                    if (type == SaleType.robux) ...[
                      _RowItem(
                        label: 'Modal (FIFO)',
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
                                ? AppColors.accentLime
                                : AppColors.dangerText,
                      ),
                    ],
                    _RowItem(
                      label: 'Tanggal Transaksi',
                      value: DateFormatter.dateTime(sale.saleDate),
                    ),
                    if (sale.notes != null && sale.notes!.isNotEmpty)
                      _RowItem(label: 'Catatan', value: sale.notes!),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              PrimaryLimeButton(
                label: 'Kirim Struk ke WhatsApp',
                icon: LucideIcons.share2,
                height: 46,
                onPressed: () async {
                  final store = ref.read(preferencesServiceProvider).storeName;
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
                    ..writeln(
                      'Tanggal : ${DateFormatter.dateTime(sale.saleDate)}',
                    )
                    ..writeln('------------------------')
                    ..writeln('Terima kasih telah berbelanja di $store!');

                  await SharePlus.instance.share(
                    ShareParams(text: receipt.toString()),
                  );
                },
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
                              ? 'Transaksi ${sale.productName} akan dihapus dari riwayat. Catatan: stock Robux yang sudah terpotong tidak otomatis dikembalikan.'
                              : 'Transaksi ${sale.productName} akan dihapus dari riwayat penjualan.',
                      tone: AlertTone.danger,
                      confirmLabel: 'Ya, Hapus',
                    );
                    if (!ok || !context.mounted) return;
                    await ref.read(salesRepositoryProvider).deleteSale(sale.id);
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
    this.valueColor = AppColors.textPrimary,
  });

  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.bgInput,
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
                color: valueColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

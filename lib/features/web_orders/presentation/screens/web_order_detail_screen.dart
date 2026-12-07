import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/services/preferences_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/dark_alert_dialog.dart';
import '../../../../core/widgets/micro_badge.dart';
import '../../../../core/widgets/primary_lime_button.dart';
import '../../../../core/widgets/surface_card.dart';
import '../../data/web_orders_repository.dart';
import '../controllers/web_orders_controller.dart';

class WebOrderDetailScreen extends ConsumerWidget {
  const WebOrderDetailScreen({super.key, required this.orderId});

  final int orderId;

  Future<void> _openWhatsApp(
    BuildContext context,
    String phone,
    String orderCode,
  ) async {
    final clean = phone.replaceAll(RegExp(r'[^0-9]'), '');
    if (clean.isEmpty) {
      await DarkAlertDialog.showMessage(
        context,
        title: 'Nomor WhatsApp Kosong',
        message: 'Pesanan ini tidak memiliki nomor WhatsApp pelanggan.',
        tone: AlertTone.warning,
      );
      return;
    }
    final normalized =
        clean.startsWith('0') ? '62${clean.substring(1)}' : clean;
    final uri = Uri.parse(
      'https://wa.me/$normalized?text=${Uri.encodeComponent('Halo, ini admin Jufa Store terkait pesanan $orderCode.')}',
    );
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context.mounted) {
        await DarkAlertDialog.showMessage(
          context,
          title: 'Gagal Membuka WhatsApp',
          message: 'Pastikan aplikasi WhatsApp terpasang di HP ini.',
          tone: AlertTone.warning,
        );
      }
    } catch (_) {
      if (context.mounted) {
        await DarkAlertDialog.showMessage(
          context,
          title: 'Gagal Membuka WhatsApp',
          message: 'Tidak dapat membuka tautan WhatsApp saat ini.',
          tone: AlertTone.warning,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orderAsync = ref.watch(webOrderByIdProvider(orderId));

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft, size: 20),
          onPressed: () => context.pop(),
        ),
        title: const Text('Detail Pesanan Web'),
      ),
      body: orderAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (order) {
          if (order == null) {
            return const Center(child: Text('Pesanan tidak ditemukan'));
          }
          final isDone = order.status == 'completed';

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
            children: [
              SurfaceCard(
                borderColor: AppColors.limeBorder,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(order.orderCode, style: AppTypography.caption),
                        MicroBadge(
                          label: isDone ? 'Selesai' : 'Menunggu Diproses',
                          tone:
                              isDone
                                  ? MicroBadgeTone.neutral
                                  : MicroBadgeTone.lime,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(order.productName, style: AppTypography.pageTitle),
                    const SizedBox(height: 4),
                    Text(
                      CurrencyFormatter.rupiah(order.totalPrice),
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
                    _InfoRow(label: 'Pelanggan', value: order.customerName),
                    _InfoRow(label: 'WhatsApp', value: order.whatsappNumber),
                    if (order.robuxAmount != null)
                      _InfoRow(
                        label: 'Jumlah Robux',
                        value: CurrencyFormatter.robux(order.robuxAmount!),
                      ),
                    _InfoRow(
                      label: 'Waktu Pesan',
                      value: DateFormatter.dateTime(order.orderedAt),
                    ),
                    if (order.notes != null && order.notes!.isNotEmpty)
                      _InfoRow(label: 'Catatan', value: order.notes!),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 46,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    backgroundColor: AppColors.bgCard,
                    foregroundColor: AppColors.textPrimary,
                    side: const BorderSide(color: AppColors.borderSubtle),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(23),
                    ),
                  ),
                  icon: const Icon(
                    LucideIcons.messageCircle,
                    size: 16,
                    color: AppColors.accentLime,
                  ),
                  label: Text(
                    'Hubungi via WhatsApp',
                    style: AppTypography.bodyMedium,
                  ),
                  onPressed:
                      () => _openWhatsApp(
                        context,
                        order.whatsappNumber,
                        order.orderCode,
                      ),
                ),
              ),
              if (!isDone) ...[
                const SizedBox(height: 10),
                PrimaryLimeButton(
                  label: 'Diproses & Selesai',
                  onPressed: () async {
                    final willDeduct =
                        order.orderType == 'robux' &&
                        (order.robuxAmount ?? 0) > 0 &&
                        ref.read(preferencesServiceProvider).isAutoDeductWebStock;
                    final ok = await DarkAlertDialog.showConfirm(
                      context,
                      title: 'Selesaikan Pesanan?',
                      message:
                          willDeduct
                              ? 'Pesanan akan ditandai selesai, dicatat ke riwayat, dan stock Robux akan terpotong otomatis.'
                              : 'Pesanan akan ditandai selesai dan dicatat ke riwayat penjualan.',
                      tone: AlertTone.warning,
                      confirmLabel: 'Ya, Selesaikan',
                    );
                    if (!ok || !context.mounted) return;
                    try {
                      await ref
                          .read(webOrdersRepositoryProvider)
                          .completeOrder(order);
                      if (!context.mounted) return;
                      await DarkAlertDialog.showMessage(
                        context,
                        title: 'Pesanan Selesai!',
                        message:
                            'Pesanan berhasil diproses & tercatat di riwayat penjualan.',
                        tone: AlertTone.success,
                      );
                    } catch (e) {
                      if (!context.mounted) return;
                      await DarkAlertDialog.showMessage(
                        context,
                        title: 'Gagal Memproses',
                        message: e.toString().replaceFirst('Bad state: ', ''),
                        tone: AlertTone.danger,
                      );
                    }
                  },
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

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
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

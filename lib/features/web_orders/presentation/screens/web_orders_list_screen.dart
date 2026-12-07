import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_ext.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/micro_badge.dart';
import '../../../../core/widgets/surface_card.dart';
import '../controllers/web_orders_controller.dart';

class WebOrdersListScreen extends ConsumerWidget {
  const WebOrdersListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(allWebOrdersProvider).valueOrNull ?? [];

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft, size: 20),
          onPressed: () => context.pop(),
        ),
        title: const Text('Pesanan Masuk Web'),
      ),
      body: SafeArea(
        child:
            orders.isEmpty
                ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: SurfaceCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 28,
                      ),
                      child: const Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            LucideIcons.globe,
                            size: 32,
                            color: AppColors.textMuted,
                          ),
                          SizedBox(height: 10),
                          Text(
                            'Belum Ada Pesanan Web',
                            style: AppTypography.cardHeading,
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Pesanan pelanggan dari website Jufa Store akan muncul otomatis di sini saat integrasi web terhubung.',
                            textAlign: TextAlign.center,
                            style: AppTypography.label,
                          ),
                        ],
                      ),
                    ),
                  ),
                )
                : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
                  itemCount: orders.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, idx) {
                    final order = orders[idx];
                    final isDone = order.status == 'completed';
                    return SurfaceCard(
                      onTap:
                          () => context.push(
                            '${AppRoutes.webOrderDetail}/${order.id}',
                          ),
                      borderColor: isDone ? null : context.accentBorder,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                order.customerName,
                                style: AppTypography.cardHeading,
                              ),
                              MicroBadge(
                                label: isDone ? 'Selesai' : 'Menunggu',
                                tone:
                                    isDone
                                        ? MicroBadgeTone.neutral
                                        : MicroBadgeTone.lime,
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${order.productName}  |  ${DateFormatter.dateTime(order.orderedAt)}',
                            style: AppTypography.micro,
                          ),
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                order.orderCode,
                                style: AppTypography.micro.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              Text(
                                CurrencyFormatter.rupiah(order.totalPrice),
                                style: AppTypography.bodyMedium.copyWith(
                                  color: context.accentText,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
      ),
    );
  }
}

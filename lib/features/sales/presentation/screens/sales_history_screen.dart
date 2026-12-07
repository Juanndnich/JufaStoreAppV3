import 'dart:io';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/dark_alert_dialog.dart';
import '../../../../core/widgets/micro_badge.dart';
import '../../../../core/widgets/surface_card.dart';
import '../../domain/sale_transaction_model.dart';
import '../controllers/sales_controller.dart';

class SalesHistoryScreen extends ConsumerStatefulWidget {
  const SalesHistoryScreen({super.key});

  @override
  ConsumerState<SalesHistoryScreen> createState() => _SalesHistoryScreenState();
}

class _SalesHistoryScreenState extends ConsumerState<SalesHistoryScreen> {
  String _filter = 'all'; // 'all', 'robux', 'premium_app'
  bool _exporting = false;

  Future<void> _exportCsv(List<SalesTransaction> items) async {
    if (_exporting) return;
    if (items.isEmpty) {
      await DarkAlertDialog.showMessage(
        context,
        title: 'Belum Ada Data',
        message: 'Belum ada transaksi penjualan untuk diekspor ke CSV.',
        tone: AlertTone.warning,
      );
      return;
    }

    setState(() => _exporting = true);
    try {
      final buf =
          StringBuffer()..writeln(
            'Tanggal,Kategori,Produk,Akun Roblox,Jumlah Robux,Harga Jual,Modal,Profit',
          );
      for (final s in items) {
        String esc(String v) {
          final safe =
              RegExp(r'^[=+\-@]').hasMatch(v) ? "'$v" : v;
          return '"${safe.replaceAll('"', '""')}"';
        }

        buf.writeln(
          '${esc(DateFormatter.dateTime(s.saleDate))},'
          '${esc(SaleType.fromKey(s.saleType).label)},'
          '${esc(s.productName)},'
          '${esc(s.robloxUsername ?? '-')},'
          '${s.robuxAmount ?? 0},'
          '${s.totalPrice},'
          '${s.costAmount},'
          '${s.profitAmount}',
        );
      }

      final dir = await getTemporaryDirectory();
      final ts = DateTime.now().millisecondsSinceEpoch;
      final file = File(p.join(dir.path, 'laporan_penjualan_jufa_$ts.csv'));
      await file.writeAsString(buf.toString());

      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          subject: 'Laporan Penjualan Jufa Store (CSV)',
        ),
      );
    } catch (e) {
      if (!mounted) return;
      await DarkAlertDialog.showMessage(
        context,
        title: 'Gagal Ekspor CSV',
        message: 'Tidak dapat mengekspor laporan CSV: $e',
        tone: AlertTone.danger,
      );
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sales = ref.watch(allSalesProvider).valueOrNull ?? [];
    final filtered =
        _filter == 'all'
            ? sales
            : sales.where((s) => s.saleType == _filter).toList();

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft, size: 20),
          onPressed: () => context.pop(),
        ),
        title: const Text('Riwayat Penjualan'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: GestureDetector(
                onTap: () => _exportCsv(filtered),
                child: const MicroBadge(label: 'Ekspor CSV'),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
              child: Row(
                children: [
                  _FilterChip(
                    label: 'Semua',
                    selected: _filter == 'all',
                    onTap: () => setState(() => _filter = 'all'),
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: 'Robux',
                    selected: _filter == SaleType.robux.key,
                    onTap: () => setState(() => _filter = SaleType.robux.key),
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: 'App Premium',
                    selected: _filter == SaleType.premiumApp.key,
                    onTap:
                        () => setState(() => _filter = SaleType.premiumApp.key),
                  ),
                ],
              ),
            ),
            Expanded(
              child:
                  filtered.isEmpty
                      ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: SurfaceCard(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 28,
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: const [
                                Icon(
                                  LucideIcons.receiptText,
                                  size: 32,
                                  color: AppColors.textMuted,
                                ),
                                SizedBox(height: 10),
                                Text(
                                  'Belum Ada Riwayat Penjualan',
                                  style: AppTypography.cardHeading,
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'Semua transaksi Robux dan App Premium yang dicatat akan tampil di sini.',
                                  textAlign: TextAlign.center,
                                  style: AppTypography.label,
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                      : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                        itemCount: filtered.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, idx) {
                          final item = filtered[idx];
                          return SurfaceCard(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 14,
                                ),
                                onTap:
                                    () => context.push(
                                      '${AppRoutes.saleDetail}/${item.id}',
                                    ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        item.productName,
                                        style: AppTypography.bodyMedium,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Text(
                                      CurrencyFormatter.rupiah(item.totalPrice),
                                      style: AppTypography.bodyMedium.copyWith(
                                        color: AppColors.accentLime,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              )
                              .animate(delay: AppMotion.cardStagger * (idx % 6))
                              .fadeIn(duration: AppMotion.cardEntrance)
                              .slideY(begin: 0.05, end: 0);
                        },
                      ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppMotion.microPress,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.accentLime : AppColors.bgCard,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? AppColors.accentLime : AppColors.borderSubtle,
          ),
        ),
        child: Text(
          label,
          style: AppTypography.micro.copyWith(
            color: selected ? AppColors.textOnLime : AppColors.textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

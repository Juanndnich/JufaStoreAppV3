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
import '../controllers/sales_controller.dart';

class SubscriptionsScreen extends ConsumerStatefulWidget {
  const SubscriptionsScreen({super.key});

  @override
  ConsumerState<SubscriptionsScreen> createState() =>
      _SubscriptionsScreenState();
}

class _SubscriptionsScreenState extends ConsumerState<SubscriptionsScreen> {
  int _filter = 0; // 0: Semua, 1: Segera Habis, 2: Aktif, 3: Habis

  int _daysLeft(DateTime expiry) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final exp = DateTime(expiry.year, expiry.month, expiry.day);
    return exp.difference(today).inDays;
  }

  String _buildRenewalMessage(String store, SalesTransaction sale) {
    final exp = sale.expiryDate!;
    final days = _daysLeft(exp);
    final statusText =
        days < 0
            ? 'telah berakhir pada ${DateFormatter.shortDate(exp)}'
            : days == 0
            ? 'berakhir HARI INI (${DateFormatter.shortDate(exp)})'
            : 'akan berakhir dalam $days hari (${DateFormatter.shortDate(exp)})';
    return 'Halo Kak! Pengingat dari *$store*.\n\n'
        'Langganan *${sale.productName}* Kakak $statusText.\n'
        'Mau perpanjang sekarang agar tetap aktif tanpa terputus? '
        'Harga perpanjangan ${CurrencyFormatter.rupiah(sale.totalPrice)}.\n\n'
        'Balas pesan ini ya Kak, terima kasih!';
  }

  Future<void> _sendFollowUp(SalesTransaction sale) async {
    UiFeedback.click();
    final store = ref.read(preferencesServiceProvider).storeName;
    final msg = _buildRenewalMessage(store, sale);
    final phone = sale.customerWhatsapp ?? '';

    if (phone.isNotEmpty) {
      final launched = await DurationParser.openWhatsappChat(
        phone: phone,
        message: msg,
      );
      if (!launched && mounted) {
        await Clipboard.setData(ClipboardData(text: msg));
        if (!mounted) return;
        await DarkAlertDialog.showMessage(
          context,
          title: 'Pesan Disalin',
          message:
              'WhatsApp tidak terbuka otomatis. Teks pengingat perpanjangan sudah disalin ke clipboard.',
          tone: AlertTone.info,
        );
      }
    } else {
      await Clipboard.setData(ClipboardData(text: msg));
      if (!mounted) return;
      await DarkAlertDialog.showMessage(
        context,
        title: 'Pesan Follow-Up Disalin!',
        message:
            'Transaksi ini belum punya nomor WA. Teks pengingat perpanjangan sudah disalin — tinggal tempel ke chat pelanggan.',
        tone: AlertTone.success,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final allSubs = ref.watch(appSubscriptionsProvider);

    final filtered =
        allSubs.where((s) {
          final days = _daysLeft(s.expiryDate!);
          return switch (_filter) {
            1 => days >= 0 && days <= 2,
            2 => days > 2,
            3 => days < 0,
            _ => true,
          };
        }).toList();

    final urgentCount =
        allSubs.where((s) {
          final d = _daysLeft(s.expiryDate!);
          return d >= 0 && d <= 2;
        }).length;
    final expiredCount =
        allSubs.where((s) => _daysLeft(s.expiryDate!) < 0).length;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft, size: 20),
          onPressed: () => context.pop(),
        ),
        title: const Text('Perpanjangan App'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: MicroBadge(
                label: '${allSubs.length} Aktif',
                tone:
                    urgentCount > 0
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
                  urgentCount > 0
                      ? AppColors.warningBorder
                      : context.accentBorder,
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Pengingat Repeat Order',
                          style: AppTypography.cardHeading,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          urgentCount > 0
                              ? '$urgentCount pelanggan segera habis (H-2)  |  $expiredCount sudah lewat'
                              : 'Pantau masa aktif pelanggan App Premium dan follow-up 1-klik ke WA.',
                          style: AppTypography.micro,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _FilterChip(
                    label: 'Semua (${allSubs.length})',
                    selected: _filter == 0,
                    onTap: () => setState(() => _filter = 0),
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: 'Segera Habis ($urgentCount)',
                    selected: _filter == 1,
                    onTap: () => setState(() => _filter = 1),
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: 'Aktif',
                    selected: _filter == 2,
                    onTap: () => setState(() => _filter = 2),
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: 'Habis ($expiredCount)',
                    selected: _filter == 3,
                    onTap: () => setState(() => _filter = 3),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            if (filtered.isEmpty)
              SurfaceCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 28,
                ),
                child: Column(
                  children: [
                    Icon(
                      LucideIcons.repeat,
                      size: 30,
                      color: context.textSecondary,
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Belum Ada Langganan Tercatat',
                      style: AppTypography.cardHeading,
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Saat mencatat penjualan App Premium, tanggal berakhir otomatis terisi dari durasi (mis. 1 Bulan) agar muncul di sini.',
                      textAlign: TextAlign.center,
                      style: AppTypography.micro,
                    ),
                  ],
                ),
              )
            else
              ...filtered.asMap().entries.map((entry) {
                final idx = entry.key;
                final sale = entry.value;
                final exp = sale.expiryDate!;
                final days = _daysLeft(exp);
                final isExpired = days < 0;
                final isUrgent = days >= 0 && days <= 2;

                final badgeLabel =
                    isExpired
                        ? 'Habis ${days.abs()}h lalu'
                        : days == 0
                        ? 'Habis Hari Ini'
                        : 'H-$days';
                final badgeTone =
                    isExpired
                        ? MicroBadgeTone.danger
                        : isUrgent
                        ? MicroBadgeTone.warning
                        : MicroBadgeTone.lime;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: SurfaceCard(
                        onTap:
                            () => context.push(
                              '${AppRoutes.saleDetail}/${sale.id}',
                            ),
                        borderColor:
                            isExpired
                                ? AppColors.dangerBorder
                                : isUrgent
                                ? AppColors.warningBorder
                                : null,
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
                                  label: badgeLabel,
                                  tone: badgeTone,
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Berakhir ${DateFormatter.shortDate(exp)}  |  ${CurrencyFormatter.rupiah(sale.totalPrice)}',
                              style: AppTypography.micro,
                            ),
                            if (sale.customerWhatsapp != null &&
                                sale.customerWhatsapp!.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                'WA: ${sale.customerWhatsapp}',
                                style: AppTypography.micro.copyWith(
                                  color: context.textPrimary,
                                ),
                              ),
                            ],
                            if (sale.notes != null &&
                                sale.notes!.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                sale.notes!,
                                style: AppTypography.micro,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                            const SizedBox(height: 10),
                            SizedBox(
                              width: double.infinity,
                              height: 36,
                              child: OutlinedButton.icon(
                                style: OutlinedButton.styleFrom(
                                  backgroundColor: context.accentBg,
                                  foregroundColor: context.accentText,
                                  side: BorderSide(color: context.accentBorder),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                icon: Icon(
                                  LucideIcons.messageCircle,
                                  size: 14,
                                  color: context.accentText,
                                ),
                                label: Text(
                                  sale.customerWhatsapp != null &&
                                          sale.customerWhatsapp!.isNotEmpty
                                      ? 'Follow-Up WA Perpanjangan'
                                      : 'Salin Pesan Perpanjangan',
                                  style: AppTypography.micro.copyWith(
                                    color: context.accentText,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                onPressed: () => _sendFollowUp(sale),
                              ),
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
        decoration:
            selected
                ? context.accentFillDecoration(borderRadius: 16)
                : BoxDecoration(
                  color: context.surfaceCard,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: context.subtleBorder),
                ),
        child: Text(
          label,
          style: AppTypography.micro.copyWith(
            color: selected ? context.onAccent : context.textSecondary,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

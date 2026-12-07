import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_theme_ext.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/micro_badge.dart';
import '../../../../core/widgets/surface_card.dart';
import '../../../app_update/presentation/controllers/app_update_controller.dart';
import '../../../premium_catalog/presentation/controllers/premium_catalog_controller.dart';
import '../../../sales/presentation/controllers/sales_controller.dart';
import '../../../settings/presentation/controllers/settings_controller.dart';
import '../../../web_orders/presentation/controllers/web_orders_controller.dart';

class MoreMenuScreen extends ConsumerWidget {
  const MoreMenuScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final webEnabled = ref.watch(webIntegrationEnabledProvider);
    final pendingOrders = ref.watch(pendingWebOrdersProvider);
    final updateState = ref.watch(appUpdateControllerProvider);
    final catalogCount =
        (ref.watch(premiumCatalogProvider).valueOrNull ?? []).length;
    final expiringCount = ref.watch(expiringSoonSubscriptionsProvider).length;
    final unpaidCount = ref.watch(unpaidSalesProvider).length;

    final cards = [
      _MenuGridItem(
        icon: LucideIcons.settings,
        title: 'Pengaturan',
        subtitle: 'Rate, PIN & biometrik',
        onTap: () => context.push(AppRoutes.appSettings),
      ),
      _MenuGridItem(
        icon: LucideIcons.chartColumn,
        title: 'Laporan Bulanan',
        subtitle: 'Laba rugi & CSV',
        onTap: () => context.push(AppRoutes.monthlyReport),
      ),
      _MenuGridItem(
        icon: LucideIcons.repeat,
        title: 'Perpanjangan App',
        subtitle: 'Repeat order WA',
        badge: expiringCount > 0 ? '$expiringCount' : null,
        highlight: expiringCount > 0,
        onTap: () => context.push(AppRoutes.subscriptions),
      ),
      _MenuGridItem(
        icon: LucideIcons.wallet,
        title: 'Kasbon & Piutang',
        subtitle: 'Tagihan belum lunas',
        badge: unpaidCount > 0 ? '$unpaidCount' : null,
        highlight: unpaidCount > 0,
        onTap: () => context.push(AppRoutes.unpaidSales),
      ),
      _MenuGridItem(
        icon: LucideIcons.sparkles,
        title: 'Katalog App',
        subtitle: 'Modal & harga reseller',
        badge: catalogCount > 0 ? '$catalogCount' : null,
        highlight: catalogCount > 0,
        onTap: () => context.push(AppRoutes.premiumCatalog),
      ),
      _MenuGridItem(
        icon: LucideIcons.user,
        title: 'Profil Toko',
        subtitle: 'Foto, banner & akun',
        onTap: () => context.push(AppRoutes.profile),
      ),
      _MenuGridItem(
        icon: LucideIcons.users,
        title: 'Tambah Investor',
        subtitle: 'Modal & bagi hasil',
        onTap: () => context.push(AppRoutes.investors),
      ),
      _MenuGridItem(
        icon: LucideIcons.palette,
        title: 'Tampilan & Tema',
        subtitle: 'Gelap, terang & HEX',
        onTap: () => context.push(AppRoutes.themeSettings),
      ),
      _MenuGridItem(
        icon: LucideIcons.calculator,
        title: 'Kalkulator',
        subtitle: 'Simulasi rate & laba',
        onTap: () => context.go(AppRoutes.calculator),
      ),
      _MenuGridItem(
        icon: LucideIcons.list,
        title: 'Riwayat',
        subtitle: 'Semua transaksi',
        onTap: () => context.push(AppRoutes.salesHistory),
      ),
      _MenuGridItem(
        icon: LucideIcons.cloud,
        title: 'Backup & Sync',
        subtitle: 'Ekspor file .json',
        badge: 'Offline',
        onTap: () => context.push(AppRoutes.backupSync),
      ),
      _MenuGridItem(
        icon: LucideIcons.globe,
        title: 'Pengaturan Web',
        subtitle: 'Koneksi & pairing',
        badge: webEnabled ? 'Aktif' : 'Opsional',
        highlight: webEnabled,
        onTap: () => context.push(AppRoutes.webConnection),
      ),
      if (webEnabled)
        _MenuGridItem(
          icon: LucideIcons.bell,
          title: 'Pesanan Web',
          subtitle: 'Order masuk web',
          badge: pendingOrders.isNotEmpty ? '${pendingOrders.length}' : null,
          highlight: pendingOrders.isNotEmpty,
          onTap: () => context.push(AppRoutes.webOrders),
        ),
      _MenuGridItem(
        icon: LucideIcons.download,
        title: 'Cek Pembaruan',
        subtitle: 'Update APK GitHub',
        badge:
            updateState.hasUpdate && updateState.latestRelease != null
                ? updateState.latestRelease!.tagName
                : 'v${updateState.installedVersion}',
        highlight: updateState.hasUpdate,
        onTap: () => context.push(AppRoutes.appUpdate),
      ),
    ];

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Menu Lainnya', style: AppTypography.pageTitle),
                MicroBadge(label: '${cards.length} Menu'),
              ],
            ),
            const SizedBox(height: 4),
            const Text(
              'Akses cepat semua fitur & modul Jufa Store',
              style: AppTypography.micro,
            ),
            const SizedBox(height: 16),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: cards.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 1.32,
              ),
              itemBuilder: (context, idx) {
                final item = cards[idx];
                return SurfaceCard(
                      onTap: item.onTap,
                      borderRadius: 16,
                      padding: const EdgeInsets.all(14),
                      borderColor:
                          item.highlight
                              ? context.accentBorder
                              : context.subtleBorder,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  color: context.accentBg,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                alignment: Alignment.center,
                                child: Icon(
                                  item.icon,
                                  size: 16,
                                  color: context.accentText,
                                ),
                              ),
                              if (item.badge != null)
                                MicroBadge(
                                  label: item.badge!,
                                  tone:
                                      item.highlight
                                          ? MicroBadgeTone.lime
                                          : MicroBadgeTone.neutral,
                                ),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.title,
                                style: AppTypography.bodyMedium.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                item.subtitle,
                                style: AppTypography.micro,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ],
                      ),
                    )
                    .animate(delay: AppMotion.cardStagger * (idx % 8))
                    .fadeIn(duration: AppMotion.cardEntrance)
                    .slideY(begin: 0.06, end: 0);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuGridItem {
  const _MenuGridItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.badge,
    this.highlight = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final String? badge;
  final bool highlight;
}

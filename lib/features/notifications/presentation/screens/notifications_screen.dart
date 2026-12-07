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
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/ui_feedback.dart';
import '../../../../core/widgets/dark_alert_dialog.dart';
import '../../../../core/widgets/micro_badge.dart';
import '../../../../core/widgets/surface_card.dart';
import '../../data/notification_repository.dart';
import '../controllers/notification_controller.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  Future<void> _markAllRead(BuildContext context, WidgetRef ref) async {
    await ref.read(notificationRepositoryProvider).markAllAsRead();
    if (!context.mounted) return;
    await DarkAlertDialog.showMessage(
      context,
      title: 'Semua Dibaca',
      message: 'Seluruh notifikasi telah ditandai sudah dibaca.',
      tone: AlertTone.success,
    );
  }

  Future<void> _deleteAll(BuildContext context, WidgetRef ref) async {
    final confirmed = await DarkAlertDialog.showConfirm(
      context,
      title: 'Hapus Semua Notifikasi?',
      message:
          'Seluruh riwayat notifikasi akan dihapus permanen dan tidak bisa dikembalikan.',
      confirmLabel: 'Hapus Semua',
      tone: AlertTone.danger,
    );
    if (!confirmed || !context.mounted) return;
    await ref.read(notificationRepositoryProvider).deleteAll();
  }

  static const _allowedRoutes = {
    AppRoutes.appUpdate,
    AppRoutes.webOrders,
    AppRoutes.stock,
    AppRoutes.salesHistory,
    AppRoutes.investors,
    AppRoutes.backupSync,
    AppRoutes.appSettings,
    AppRoutes.subscriptions,
    AppRoutes.unpaidSales,
    AppRoutes.monthlyReport,
  };

  Future<void> _handleTap(
    BuildContext context,
    WidgetRef ref,
    AppNotification item,
  ) async {
    if (!item.isRead) {
      await ref.read(notificationRepositoryProvider).markAsRead(item.id);
    }
    final payload = item.payload;
    if (context.mounted &&
        payload != null &&
        _allowedRoutes.contains(payload)) {
      context.push(payload);
    }
  }

  String _tagLabel(String category) => switch (category) {
    'update' => 'UPDATE',
    'loan' => 'PINJAMAN',
    'order' => 'PESANAN WEB',
    'subscription' => 'PERPANJANGAN',
    _ => 'SISTEM',
  };

  Color _tagColor(BuildContext context, String category) => switch (category) {
    'update' => context.accentText,
    'loan' => AppColors.warningText,
    'order' => const Color(0xFFA78BFA),
    'subscription' => AppColors.warningText,
    _ => AppColors.info,
  };

  String _formatTime(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inMinutes < 1) return 'Kurang dari 1 menit lalu';
    if (diff.inMinutes < 60) return '${diff.inMinutes} menit lalu';
    if (diff.inHours < 24 && now.day == dt.day) {
      return '${diff.inHours} jam lalu';
    }
    return DateFormatter.dateTime(dt);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notificationsAsync = ref.watch(allNotificationsProvider);
    final notifications = notificationsAsync.valueOrNull ?? [];
    final unreadCount = ref.watch(unreadNotificationCountProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    GestureDetector(
                      onTap: () {
                        UiFeedback.click();
                        context.pop();
                      },
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: context.surfaceCard,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: context.subtleBorder),
                        ),
                        alignment: Alignment.center,
                        child: Icon(
                          LucideIcons.arrowLeft,
                          size: 16,
                          color: context.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Notifikasi', style: AppTypography.pageTitle),
                        Text(
                          'Riwayat pemberitahuan aplikasi',
                          style: AppTypography.micro,
                        ),
                      ],
                    ),
                  ],
                ),
                if (unreadCount > 0)
                  MicroBadge(
                    label: '$unreadCount Belum Dibaca',
                    tone: MicroBadgeTone.lime,
                  ),
              ],
            ),
            const SizedBox(height: 14),
            // Action Row: Baca Semua & Hapus Semua
            Row(
              children: [
                Expanded(
                  child: _ActionPillButton(
                    icon: LucideIcons.checkCheck,
                    label: 'Baca Semua',
                    accentColor: context.accentText,
                    enabled: unreadCount > 0,
                    onTap: () => _markAllRead(context, ref),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _ActionPillButton(
                    icon: LucideIcons.trash2,
                    label: 'Hapus Semua',
                    accentColor: AppColors.dangerText,
                    enabled: notifications.isNotEmpty,
                    onTap: () => _deleteAll(context, ref),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (notifications.isEmpty)
              SurfaceCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 28,
                ),
                child: Column(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: context.accentBg,
                        shape: BoxShape.circle,
                        border: Border.all(color: context.accentBorder),
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        LucideIcons.bellOff,
                        size: 20,
                        color: context.accentText,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Belum Ada Notifikasi',
                      style: AppTypography.cardHeading,
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Riwayat pembaruan aplikasi, pengingat pinjaman, backup, dan pesanan web akan muncul di sini.',
                      textAlign: TextAlign.center,
                      style: AppTypography.micro,
                    ),
                  ],
                ),
              )
            else ...[
              Text(
                'RIWAYAT TERBARU',
                style: AppTypography.micro.copyWith(
                  letterSpacing: 0.6,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
              for (int i = 0; i < notifications.length; i++) ...[
                _NotificationCard(
                      item: notifications[i],
                      tagLabel: _tagLabel(notifications[i].category),
                      tagColor: _tagColor(context, notifications[i].category),
                      timeLabel: _formatTime(notifications[i].createdAt),
                      onTap: () => _handleTap(context, ref, notifications[i]),
                      onDelete:
                          () => ref
                              .read(notificationRepositoryProvider)
                              .deleteById(notifications[i].id),
                    )
                    .animate(delay: AppMotion.cardStagger * (i < 6 ? i : 6))
                    .fadeIn(duration: AppMotion.cardEntrance)
                    .slideY(begin: 0.04, end: 0),
                const SizedBox(height: 10),
              ],
              const SizedBox(height: 4),
              const Text(
                'Ketuk notifikasi untuk menandai sudah dibaca atau membuka halaman terkait.',
                style: AppTypography.micro,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ActionPillButton extends StatelessWidget {
  const _ActionPillButton({
    required this.icon,
    required this.label,
    required this.accentColor,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color accentColor;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final effectiveColor =
        enabled ? accentColor : AppColors.textMuted.withValues(alpha: 0.5);
    return GestureDetector(
      onTap:
          enabled
              ? () {
                UiFeedback.click();
                onTap();
              }
              : null,
      child: Container(
        height: 42,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color:
              enabled
                  ? accentColor.withValues(alpha: 0.13)
                  : AppColors.bgCard.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color:
                enabled
                    ? accentColor.withValues(alpha: 0.38)
                    : AppColors.borderSubtle,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 15, color: effectiveColor),
            const SizedBox(width: 6),
            Text(
              label,
              style: AppTypography.caption.copyWith(
                color: effectiveColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({
    required this.item,
    required this.tagLabel,
    required this.tagColor,
    required this.timeLabel,
    required this.onTap,
    required this.onDelete,
  });

  final AppNotification item;
  final String tagLabel;
  final Color tagColor;
  final String timeLabel;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final unread = !item.isRead;
    return SurfaceCard(
      onTap: onTap,
      borderRadius: 16,
      padding: const EdgeInsets.all(14),
      backgroundColor:
          unread
              ? context.surfaceCard
              : context.surfaceCard.withValues(alpha: 0.65),
      borderColor:
          unread ? tagColor.withValues(alpha: 0.45) : context.subtleBorder,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: tagColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  tagLabel,
                  style: AppTypography.micro.copyWith(
                    color: tagColor,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Row(
                children: [
                  Text(timeLabel, style: AppTypography.micro),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () {
                      UiFeedback.softClick();
                      onDelete();
                    },
                    child: const Icon(
                      LucideIcons.x,
                      size: 14,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            item.title,
            style: AppTypography.bodyMedium.copyWith(
              fontWeight: unread ? FontWeight.w600 : FontWeight.w500,
              color: unread ? context.textPrimary : context.textSecondary,
            ),
          ),
          const SizedBox(height: 3),
          Text(item.body, style: AppTypography.micro),
        ],
      ),
    );
  }
}

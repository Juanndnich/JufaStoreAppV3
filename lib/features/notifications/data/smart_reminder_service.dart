import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/app_database.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/services/local_notification_service.dart';
import '../../../core/services/preferences_service.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import 'notification_repository.dart';

class SmartReminderService {
  SmartReminderService(this._db, this._prefs, this._notifRepo, this._localNotif);

  final AppDatabase _db;
  final PreferencesService _prefs;
  final NotificationRepository _notifRepo;
  final LocalNotificationService _localNotif;

  bool _running = false;

  Future<void> checkDailyReminders() async {
    if (_running || !_prefs.isOnboardingDone) return;
    _running = true;
    try {
      final now = DateTime.now();
      final todayKey =
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
      if (_prefs.lastReminderCheckDate == todayKey) return;

      final today = DateTime(now.year, now.month, now.day);
      final batches = await _db.stockDao.getAllBatches();
      final investors = await _db.investorDao.getAllInvestors();

      int notifId = 2001;

      // 1. Loan batches due within 3 days or overdue
      for (final b in batches) {
        if (b.isLoanPaid || b.loanAmount <= 0 || b.dueDate == null) continue;
        final due = DateTime(b.dueDate!.year, b.dueDate!.month, b.dueDate!.day);
        final daysLeft = due.difference(today).inDays;
        if (daysLeft <= 3) {
          final status =
              daysLeft < 0
                  ? 'Terlambat ${daysLeft.abs()} hari'
                  : daysLeft == 0
                  ? 'Jatuh tempo HARI INI'
                  : 'Jatuh tempo $daysLeft hari lagi';
          final title = 'Pengingat Pinjaman: ${b.sourceName}';
          final body =
              'Pinjaman ${CurrencyFormatter.rupiah(b.loanAmount)} ($status — ${DateFormatter.shortDate(due)}).';
          await _notifRepo.addNotification(
            title: title,
            body: body,
            category: 'loan',
            payload: AppRoutes.stock,
          );
          await _localNotif.showReminder(
            id: notifId++,
            title: title,
            body: body,
            payload: AppRoutes.stock,
          );
        }
      }

      // 2. Investors target return date within 3 days or overdue
      for (final inv in investors) {
        if (inv.isReturned || inv.targetReturnDate == null) continue;
        final due = DateTime(
          inv.targetReturnDate!.year,
          inv.targetReturnDate!.month,
          inv.targetReturnDate!.day,
        );
        final daysLeft = due.difference(today).inDays;
        if (daysLeft <= 3) {
          final status =
              daysLeft < 0
                  ? 'Terlambat ${daysLeft.abs()} hari'
                  : daysLeft == 0
                  ? 'Target pengembalian HARI INI'
                  : 'Target pengembalian $daysLeft hari lagi';
          final title = 'Target Investor: ${inv.name}';
          final body =
              'Modal ${CurrencyFormatter.rupiah(inv.capitalAmount)} ($status — ${DateFormatter.shortDate(due)}).';
          await _notifRepo.addNotification(
            title: title,
            body: body,
            category: 'loan',
            payload: AppRoutes.investors,
          );
          await _localNotif.showReminder(
            id: notifId++,
            title: title,
            body: body,
            payload: AppRoutes.investors,
          );
        }
      }

      // 3. Low Robux stock warning (only when store has stock > 0 and <= threshold)
      final totalActiveRobux = batches.fold<int>(
        0,
        (sum, b) => sum + b.remainingRobux,
      );
      final threshold = _prefs.lowStockThreshold;
      if (totalActiveRobux > 0 &&
          threshold > 0 &&
          totalActiveRobux <= threshold) {
        const title = 'Stok Robux Menipis';
        final body =
            'Sisa stok aktif tinggal ${CurrencyFormatter.robux(totalActiveRobux)}. Segera restock agar penjualan tetap lancar.';
        await _notifRepo.addNotification(
          title: title,
          body: body,
          category: 'system',
          payload: AppRoutes.stock,
        );
        await _localNotif.showReminder(
          id: notifId++,
          title: title,
          body: body,
          payload: AppRoutes.stock,
        );
      }

      // 4. App Premium subscriptions expiring within 2 days
      final sales = await _db.salesDao.getAllSales();
      for (final s in sales) {
        if (s.saleType != 'premium_app' || s.expiryDate == null) continue;
        final exp = DateTime(
          s.expiryDate!.year,
          s.expiryDate!.month,
          s.expiryDate!.day,
        );
        final daysLeft = exp.difference(today).inDays;
        if (daysLeft >= 0 && daysLeft <= 2) {
          final status =
              daysLeft == 0
                  ? 'berakhir HARI INI'
                  : 'berakhir $daysLeft hari lagi';
          final title = 'Perpanjangan App: ${s.productName}';
          final body =
              'Langganan ${s.productName} $status (${DateFormatter.shortDate(exp)}). Ketuk untuk follow-up WA pelanggan.';
          await _notifRepo.addNotification(
            title: title,
            body: body,
            category: 'subscription',
            payload: AppRoutes.subscriptions,
          );
          await _localNotif.showReminder(
            id: notifId++,
            title: title,
            body: body,
            payload: AppRoutes.subscriptions,
          );
        }
      }

      await _prefs.setLastReminderCheckDate(todayKey);
    } catch (_) {
      // Ignore silent reminder failures
    } finally {
      _running = false;
    }
  }
}

final smartReminderServiceProvider = Provider<SmartReminderService>((ref) {
  return SmartReminderService(
    ref.watch(appDatabaseProvider),
    ref.watch(preferencesServiceProvider),
    ref.watch(notificationRepositoryProvider),
    ref.watch(localNotificationServiceProvider),
  );
});

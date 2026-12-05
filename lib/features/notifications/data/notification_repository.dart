import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/app_database.dart';

class NotificationRepository {
  NotificationRepository(this._db);

  final AppDatabase _db;

  Stream<List<AppNotification>> watchAll() =>
      _db.notificationDao.watchAllNotifications();

  Future<int> addNotification({
    required String title,
    required String body,
    String category = 'system',
    String? payload,
  }) {
    return _db.notificationDao.insertNotification(
      AppNotificationsCompanion.insert(
        title: title,
        body: body,
        category: Value(category),
        payload: Value(payload),
      ),
    );
  }

  Future<void> markAsRead(int id) => _db.notificationDao.markAsRead(id);

  Future<void> markAllAsRead() => _db.notificationDao.markAllAsRead();

  Future<int> deleteById(int id) =>
      _db.notificationDao.deleteNotificationById(id);

  Future<int> deleteAll() => _db.notificationDao.deleteAllNotifications();
}

final notificationRepositoryProvider = Provider<NotificationRepository>((ref) {
  return NotificationRepository(ref.watch(appDatabaseProvider));
});

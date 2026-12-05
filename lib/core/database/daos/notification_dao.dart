import 'package:drift/drift.dart';
import '../app_database.dart';
import '../tables/app_notifications_table.dart';

part 'notification_dao.g.dart';

@DriftAccessor(tables: [AppNotifications])
class NotificationDao extends DatabaseAccessor<AppDatabase>
    with _$NotificationDaoMixin {
  NotificationDao(super.db);

  Stream<List<AppNotification>> watchAllNotifications() {
    return (select(appNotifications)..orderBy([
      (t) => OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc),
      (t) => OrderingTerm(expression: t.id, mode: OrderingMode.desc),
    ])).watch();
  }

  Future<int> insertNotification(AppNotificationsCompanion entry) {
    return into(appNotifications).insert(entry);
  }

  Future<void> markAsRead(int id) {
    return (update(appNotifications)..where(
      (t) => t.id.equals(id),
    )).write(const AppNotificationsCompanion(isRead: Value(true)));
  }

  Future<void> markAllAsRead() {
    return (update(appNotifications)..where(
      (t) => t.isRead.equals(false),
    )).write(const AppNotificationsCompanion(isRead: Value(true)));
  }

  Future<int> deleteNotificationById(int id) {
    return (delete(appNotifications)..where((t) => t.id.equals(id))).go();
  }

  Future<int> deleteAllNotifications() {
    return delete(appNotifications).go();
  }
}

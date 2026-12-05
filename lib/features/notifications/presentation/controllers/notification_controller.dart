import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/database/app_database.dart';
import '../../data/notification_repository.dart';

final allNotificationsProvider = StreamProvider<List<AppNotification>>((ref) {
  return ref.watch(notificationRepositoryProvider).watchAll();
});

final unreadNotificationCountProvider = Provider<int>((ref) {
  final list = ref.watch(allNotificationsProvider).valueOrNull ?? [];
  return list.where((n) => !n.isRead).length;
});

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/database/app_database.dart';
import '../../data/web_orders_repository.dart';

final allWebOrdersProvider = StreamProvider<List<WebOrder>>((ref) {
  return ref.watch(webOrdersRepositoryProvider).watchWebOrders();
});

final webOrderByIdProvider = StreamProvider.family<WebOrder?, int>((ref, id) {
  return ref.watch(webOrdersRepositoryProvider).watchWebOrderById(id);
});

final pendingWebOrdersProvider = Provider<List<WebOrder>>((ref) {
  final orders = ref.watch(allWebOrdersProvider).valueOrNull ?? [];
  return orders.where((o) => o.status == 'pending').toList();
});

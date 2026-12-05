import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/database/app_database.dart';
import '../../data/sales_repository.dart';

final allSalesProvider = StreamProvider<List<SalesTransaction>>((ref) {
  return ref.watch(salesRepositoryProvider).watchAllSales();
});

final saleByIdProvider = StreamProvider.family<SalesTransaction?, int>((
  ref,
  id,
) {
  return ref.watch(salesRepositoryProvider).watchSaleById(id);
});

final todayOmzetProvider = Provider<int>((ref) {
  final sales = ref.watch(allSalesProvider).valueOrNull ?? [];
  final now = DateTime.now();
  return sales
      .where(
        (s) =>
            s.saleDate.year == now.year &&
            s.saleDate.month == now.month &&
            s.saleDate.day == now.day,
      )
      .fold<int>(0, (sum, s) => sum + s.totalPrice);
});

final todayProfitProvider = Provider<int>((ref) {
  final sales = ref.watch(allSalesProvider).valueOrNull ?? [];
  final now = DateTime.now();
  return sales
      .where(
        (s) =>
            s.saleDate.year == now.year &&
            s.saleDate.month == now.month &&
            s.saleDate.day == now.day,
      )
      .fold<int>(0, (sum, s) => sum + s.profitAmount);
});

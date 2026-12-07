import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/database/app_database.dart';
import '../../data/sales_repository.dart';
import '../../domain/sale_transaction_model.dart';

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

final unpaidSalesProvider = Provider<List<SalesTransaction>>((ref) {
  final sales = ref.watch(allSalesProvider).valueOrNull ?? [];
  return sales
      .where(
        (s) => s.paymentStatus == 'unpaid' && s.totalPrice > s.paidAmount,
      )
      .toList();
});

final totalUnpaidReceivablesProvider = Provider<int>((ref) {
  final unpaid = ref.watch(unpaidSalesProvider);
  return unpaid.fold<int>(0, (sum, s) => sum + (s.totalPrice - s.paidAmount));
});

final appSubscriptionsProvider = Provider<List<SalesTransaction>>((ref) {
  final sales = ref.watch(allSalesProvider).valueOrNull ?? [];
  final subs =
      sales
          .where(
            (s) =>
                s.saleType == SaleType.premiumApp.key && s.expiryDate != null,
          )
          .toList()
        ..sort((a, b) => a.expiryDate!.compareTo(b.expiryDate!));
  return subs;
});

final expiringSoonSubscriptionsProvider = Provider<List<SalesTransaction>>((
  ref,
) {
  final subs = ref.watch(appSubscriptionsProvider);
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  return subs.where((s) {
    final exp = DateTime(
      s.expiryDate!.year,
      s.expiryDate!.month,
      s.expiryDate!.day,
    );
    final daysLeft = exp.difference(today).inDays;
    return daysLeft <= 2 && daysLeft >= -7;
  }).toList();
});

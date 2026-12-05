import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/app_database.dart';
import '../../../core/services/preferences_service.dart';
import '../../sales/data/sales_repository.dart';

class WebOrdersRepository {
  WebOrdersRepository(this._db, this._salesRepo, this._prefs);

  final AppDatabase _db;
  final SalesRepository _salesRepo;
  final PreferencesService _prefs;

  Stream<List<WebOrder>> watchWebOrders() => _db.salesDao.watchWebOrders();

  Stream<WebOrder?> watchWebOrderById(int id) =>
      _db.salesDao.watchWebOrderById(id);

  Future<void> completeOrder(WebOrder order) async {
    if (order.status == 'completed') return;

    await _db.transaction(() async {
      if (order.orderType == 'robux' &&
          (order.robuxAmount ?? 0) > 0 &&
          _prefs.isAutoDeductWebStock) {
        final robux = order.robuxAmount!;
        final effectiveRate = robux > 0 ? order.totalPrice / robux : 0.0;
        await _salesRepo.recordRobuxSale(
          robuxAmount: robux,
          sellRate: effectiveRate,
          totalPrice: order.totalPrice,
          saleDate: DateTime.now(),
          robloxUsername: order.customerName,
          notes: 'Pesanan Web ${order.orderCode}',
        );
      } else {
        await _salesRepo.recordPremiumAppSale(
          appName: order.productName,
          durationLabel: 'Pesanan Web',
          totalPrice: order.totalPrice,
          saleDate: DateTime.now(),
          notes: 'Pesanan Web ${order.orderCode} (${order.customerName})',
        );
      }

      await _db.salesDao.updateWebOrderStatus(order.id, 'completed');
    });
  }
}

final webOrdersRepositoryProvider = Provider<WebOrdersRepository>((ref) {
  return WebOrdersRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(salesRepositoryProvider),
    ref.watch(preferencesServiceProvider),
  );
});

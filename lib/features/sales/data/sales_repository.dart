import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/app_database.dart';
import '../../stock/data/stock_repository.dart';
import '../domain/sale_transaction_model.dart';

class SalesRepository {
  SalesRepository(this._db, this._stockRepo);

  final AppDatabase _db;
  final StockRepository _stockRepo;

  Stream<List<SalesTransaction>> watchAllSales() =>
      _db.salesDao.watchAllSales();

  Stream<SalesTransaction?> watchSaleById(int id) =>
      _db.salesDao.watchSaleById(id);

  Future<int> recordRobuxSale({
    required int robuxAmount,
    required double sellRate,
    required int totalPrice,
    required DateTime saleDate,
    String? robloxUsername,
    String? notes,
  }) async {
    return _db.transaction(() async {
      final deduction = await _stockRepo.deductStockFifo(
        robuxAmount: robuxAmount,
        isPersonalUsage: false,
        saleRevenue: totalPrice,
      );
      final profit = totalPrice - deduction.totalCost;

      return _db.salesDao.insertSale(
        SalesTransactionsCompanion.insert(
          saleType: SaleType.robux.key,
          productName: 'Top-Up $robuxAmount R\$',
          robloxUsername: Value(
            robloxUsername?.trim().isEmpty == true
                ? null
                : robloxUsername?.trim(),
          ),
          robuxAmount: Value(robuxAmount),
          sellRate: Value(sellRate),
          totalPrice: totalPrice,
          costAmount: Value(deduction.totalCost),
          profitAmount: Value(profit),
          saleDate: saleDate,
          notes: Value(notes?.trim().isEmpty == true ? null : notes?.trim()),
        ),
      );
    });
  }

  Future<int> recordPremiumAppSale({
    required String appName,
    required String durationLabel,
    required int totalPrice,
    required DateTime saleDate,
    String? notes,
  }) {
    return _db.salesDao.insertSale(
      SalesTransactionsCompanion.insert(
        saleType: SaleType.premiumApp.key,
        productName: '${appName.trim()} (${durationLabel.trim()})',
        durationLabel: Value(durationLabel.trim()),
        totalPrice: totalPrice,
        costAmount: const Value(0),
        profitAmount: Value(totalPrice),
        saleDate: saleDate,
        notes: Value(notes?.trim().isEmpty == true ? null : notes?.trim()),
      ),
    );
  }

  Future<void> deleteSale(int id) => _db.salesDao.deleteSaleById(id);
}

final salesRepositoryProvider = Provider<SalesRepository>((ref) {
  return SalesRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(stockRepositoryProvider),
  );
});

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/app_database.dart';
import '../../stock/data/stock_repository.dart';
import '../../stock/domain/stock_batch_model.dart';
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
    String? customerWhatsapp,
    String paymentStatus = 'paid',
    int? paidAmount,
  }) async {
    final effectivePaid =
        paymentStatus == 'unpaid'
            ? (paidAmount ?? 0).clamp(0, totalPrice)
            : totalPrice;
    final effectiveStatus =
        effectivePaid >= totalPrice ? 'paid' : 'unpaid';

    return _db.transaction(() async {
      final deduction = await _stockRepo.deductStockFifo(
        robuxAmount: robuxAmount,
        isPersonalUsage: false,
        saleRevenue: totalPrice,
      );
      final profit = totalPrice - deduction.totalCost;

      final saleId = await _db.salesDao.insertSale(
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
          customerWhatsapp: Value(
            customerWhatsapp?.trim().isEmpty == true
                ? null
                : customerWhatsapp?.trim(),
          ),
          paymentStatus: Value(effectiveStatus),
          paidAmount: Value(effectivePaid),
        ),
      );

      for (final slice in deduction.slices) {
        await _db.salesDao.insertSaleAllocation(
          SaleBatchAllocationsCompanion.insert(
            saleId: saleId,
            batchId: slice.batchId,
            robuxDeducted: slice.robuxDeducted,
            revenueAllocated: Value(slice.revenueAllocated),
          ),
        );
      }

      return saleId;
    });
  }

  Future<int> recordPremiumAppSale({
    required String appName,
    required String durationLabel,
    required int totalPrice,
    required DateTime saleDate,
    int costAmount = 0,
    String? notes,
    String? customerWhatsapp,
    DateTime? expiryDate,
    String paymentStatus = 'paid',
    int? paidAmount,
  }) {
    final safeCost = costAmount < 0 ? 0 : costAmount;
    final profit = totalPrice - safeCost;
    final effectivePaid =
        paymentStatus == 'unpaid'
            ? (paidAmount ?? 0).clamp(0, totalPrice)
            : totalPrice;
    final effectiveStatus =
        effectivePaid >= totalPrice ? 'paid' : 'unpaid';

    return _db.salesDao.insertSale(
      SalesTransactionsCompanion.insert(
        saleType: SaleType.premiumApp.key,
        productName: '${appName.trim()} (${durationLabel.trim()})',
        durationLabel: Value(durationLabel.trim()),
        totalPrice: totalPrice,
        costAmount: Value(safeCost),
        profitAmount: Value(profit),
        saleDate: saleDate,
        notes: Value(notes?.trim().isEmpty == true ? null : notes?.trim()),
        customerWhatsapp: Value(
          customerWhatsapp?.trim().isEmpty == true
              ? null
              : customerWhatsapp?.trim(),
        ),
        expiryDate: Value(expiryDate),
        paymentStatus: Value(effectiveStatus),
        paidAmount: Value(effectivePaid),
      ),
    );
  }

  Future<void> markSalePaid(int saleId, int totalPrice) {
    return _db.salesDao.markSalePaid(saleId, totalPrice);
  }

  /// Deletes a sale and automatically restores deducted FIFO Robux stock if allocations exist.
  Future<int> deleteSale(int id) async {
    return _db.transaction(() async {
      final allocations = await _db.salesDao.getAllocationsForSale(id);
      int restoredRobux = 0;
      if (allocations.isNotEmpty) {
        restoredRobux = await _stockRepo.restoreBatchSlices(
          allocations
              .map(
                (a) => BatchDeductionSlice(
                  batchId: a.batchId,
                  robuxDeducted: a.robuxDeducted,
                  revenueAllocated: a.revenueAllocated,
                ),
              )
              .toList(),
        );
        await _db.salesDao.deleteAllocationsForSale(id);
      }
      await _db.salesDao.deleteSaleById(id);
      return restoredRobux;
    });
  }
}

final salesRepositoryProvider = Provider<SalesRepository>((ref) {
  return SalesRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(stockRepositoryProvider),
  );
});

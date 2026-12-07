import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/app_database.dart';
import '../domain/stock_batch_model.dart';

class StockRepository {
  StockRepository(this._db);

  final AppDatabase _db;

  Stream<List<StockBatche>> watchActiveBatches() =>
      _db.stockDao.watchActiveBatches();

  Stream<List<StockBatche>> watchCompletedBatches() =>
      _db.stockDao.watchCompletedBatches();

  Stream<StockBatche?> watchBatchById(int id) =>
      _db.stockDao.watchBatchById(id);

  Stream<List<PersonalUsage>> watchPersonalUsages() =>
      _db.stockDao.watchPersonalUsages();

  Future<int> getTotalActiveRobux() async {
    final batches = await _db.stockDao.getActiveBatchesFifo();
    return batches.fold<int>(0, (sum, b) => sum + b.remainingRobux);
  }

  /// Calculates estimated FIFO cost for [robuxAmount] without mutating DB.
  Future<int> estimateFifoCost(int robuxAmount) async {
    if (robuxAmount <= 0) return 0;
    final batches = await _db.stockDao.getActiveBatchesFifo();
    if (batches.isEmpty) return 0;

    int remaining = robuxAmount;
    double cost = 0;
    double lastRate = batches.last.buyRate;

    for (final batch in batches) {
      if (remaining <= 0) break;
      final take =
          remaining <= batch.remainingRobux ? remaining : batch.remainingRobux;
      cost += take * batch.buyRate;
      remaining -= take;
      lastRate = batch.buyRate;
    }

    if (remaining > 0) {
      cost += remaining * lastRate;
    }
    return cost.round();
  }

  Future<int> addNewBatch({
    required String sourceName,
    required int robuxAmount,
    required double buyRate,
    required int totalCost,
    required FundingSource fundingSource,
    required int personalAmount,
    required int loanAmount,
    required DateTime purchaseDate,
    DateTime? loanDate,
    DateTime? dueDate,
    String? notes,
    bool isRemainderInput = false,
  }) {
    final hasLoan =
        fundingSource == FundingSource.loan ||
        fundingSource == FundingSource.combined;
    return _db.stockDao.insertBatch(
      StockBatchesCompanion.insert(
        sourceName: sourceName.trim(),
        initialRobux: robuxAmount,
        remainingRobux: robuxAmount,
        buyRate: buyRate,
        totalCost: totalCost,
        fundingSource: fundingSource.key,
        personalAmount: Value(personalAmount),
        loanAmount: Value(loanAmount),
        purchaseDate: purchaseDate,
        loanDate: Value(hasLoan ? loanDate : null),
        dueDate: Value(hasLoan ? dueDate : null),
        isLoanPaid: Value(!hasLoan),
        isRemainderInput: Value(isRemainderInput),
        notes: Value(notes?.trim().isEmpty == true ? null : notes?.trim()),
      ),
    );
  }

  /// Deducts Robux from active batches using FIFO order.
  /// If [isPersonalUsage] is false, [saleRevenue] is distributed proportionally.
  Future<FifoDeductionResult> deductStockFifo({
    required int robuxAmount,
    required bool isPersonalUsage,
    int saleRevenue = 0,
  }) async {
    if (robuxAmount <= 0) {
      throw ArgumentError('Jumlah Robux harus lebih dari 0.');
    }

    return _db.transaction(() async {
      final batches = await _db.stockDao.getActiveBatchesFifo();
      final totalAvailable = batches.fold<int>(
        0,
        (sum, b) => sum + b.remainingRobux,
      );

      if (totalAvailable < robuxAmount) {
        throw StateError(
          'Stock Robux tidak mencukupi (tersedia $totalAvailable R\$, dibutuhkan $robuxAmount R\$).',
        );
      }

      int remainingToDeduct = robuxAmount;
      double totalCost = 0;
      int? firstBatchId;
      int revenueDistributed = 0;
      final slices = <BatchDeductionSlice>[];

      for (final batch in batches) {
        if (remainingToDeduct <= 0) break;
        final take =
            remainingToDeduct <= batch.remainingRobux
                ? remainingToDeduct
                : batch.remainingRobux;

        firstBatchId ??= batch.id;
        totalCost += take * batch.buyRate;

        int batchRevenue = 0;
        if (!isPersonalUsage && saleRevenue > 0) {
          if (remainingToDeduct == take) {
            batchRevenue = saleRevenue - revenueDistributed;
          } else {
            batchRevenue = ((saleRevenue * take) / robuxAmount).round();
            revenueDistributed += batchRevenue;
          }
        }

        final updated = batch.copyWith(
          remainingRobux: batch.remainingRobux - take,
          soldRobux: isPersonalUsage ? batch.soldRobux : batch.soldRobux + take,
          personalUsedRobux:
              isPersonalUsage
                  ? batch.personalUsedRobux + take
                  : batch.personalUsedRobux,
          revenueGenerated: batch.revenueGenerated + batchRevenue,
        );
        await _db.stockDao.updateBatch(updated);
        slices.add(
          BatchDeductionSlice(
            batchId: batch.id,
            robuxDeducted: take,
            revenueAllocated: batchRevenue,
          ),
        );
        remainingToDeduct -= take;
      }

      return FifoDeductionResult(
        totalCost: totalCost.round(),
        deductedRobux: robuxAmount,
        primaryBatchId: firstBatchId,
        slices: slices,
      );
    });
  }

  /// Restores previously deducted FIFO slices back to their source batches.
  Future<int> restoreBatchSlices(List<BatchDeductionSlice> slices) async {
    if (slices.isEmpty) return 0;
    return _db.transaction(() async {
      int restoredRobux = 0;
      for (final slice in slices) {
        final batch = await _db.stockDao.getBatchById(slice.batchId);
        if (batch == null) continue;
        final nextRemaining = (batch.remainingRobux + slice.robuxDeducted)
            .clamp(0, batch.initialRobux);
        final nextSold = (batch.soldRobux - slice.robuxDeducted).clamp(
          0,
          batch.initialRobux,
        );
        final nextRevenue = (batch.revenueGenerated - slice.revenueAllocated)
            .clamp(0, 1 << 60);
        await _db.stockDao.updateBatch(
          batch.copyWith(
            remainingRobux: nextRemaining,
            soldRobux: nextSold,
            revenueGenerated: nextRevenue,
          ),
        );
        restoredRobux += slice.robuxDeducted;
      }
      return restoredRobux;
    });
  }

  Future<void> recordPersonalUsage({
    required int robuxAmount,
    required String purpose,
    required DateTime usageDate,
  }) async {
    await _db.transaction(() async {
      final result = await deductStockFifo(
        robuxAmount: robuxAmount,
        isPersonalUsage: true,
      );
      await _db.stockDao.insertPersonalUsage(
        PersonalUsagesCompanion.insert(
          robuxAmount: robuxAmount,
          purpose: purpose.trim(),
          usageDate: usageDate,
          batchId: Value(result.primaryBatchId),
        ),
      );
    });
  }

  Future<void> markLoanPaid(int batchId) => _db.stockDao.markLoanPaid(batchId);

  Future<bool> updateBatchDetails({
    required StockBatche batch,
    required String sourceName,
    String? notes,
    DateTime? loanDate,
    DateTime? dueDate,
  }) {
    final trimmedNotes = notes?.trim();
    final updated = batch.copyWith(
      sourceName: sourceName.trim(),
      notes: Value(
        trimmedNotes == null || trimmedNotes.isEmpty ? null : trimmedNotes,
      ),
      loanDate: Value(loanDate),
      dueDate: Value(dueDate),
    );
    return _db.stockDao.updateBatch(updated);
  }

  Future<void> deleteBatch(int batchId) =>
      _db.stockDao.deleteBatchById(batchId);
}

final stockRepositoryProvider = Provider<StockRepository>((ref) {
  return StockRepository(ref.watch(appDatabaseProvider));
});

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/database/app_database.dart';
import '../../data/stock_repository.dart';

final activeStockBatchesProvider = StreamProvider<List<StockBatche>>((ref) {
  return ref.watch(stockRepositoryProvider).watchActiveBatches();
});

final completedStockBatchesProvider = StreamProvider<List<StockBatche>>((ref) {
  return ref.watch(stockRepositoryProvider).watchCompletedBatches();
});

final personalUsagesProvider = StreamProvider<List<PersonalUsage>>((ref) {
  return ref.watch(stockRepositoryProvider).watchPersonalUsages();
});

final stockBatchByIdProvider = StreamProvider.family<StockBatche?, int>((
  ref,
  id,
) {
  return ref.watch(stockRepositoryProvider).watchBatchById(id);
});

final totalActiveRobuxProvider = Provider<int>((ref) {
  final batches = ref.watch(activeStockBatchesProvider).valueOrNull ?? [];
  return batches.fold<int>(0, (sum, b) => sum + b.remainingRobux);
});

/// Weighted average buy rate of active stock batches (0 if no active stock).
final activeAverageBuyRateProvider = Provider<double>((ref) {
  final batches = ref.watch(activeStockBatchesProvider).valueOrNull ?? [];
  final totalRobux = batches.fold<int>(0, (sum, b) => sum + b.remainingRobux);
  if (totalRobux <= 0) return 0;
  final totalValue = batches.fold<double>(
    0,
    (sum, b) => sum + (b.remainingRobux * b.buyRate),
  );
  return totalValue / totalRobux;
});

/// Unpaid loan batches (both active and depleted) sorted by nearest due date.
final unpaidLoanBatchesProvider = Provider<List<StockBatche>>((ref) {
  final active = ref.watch(activeStockBatchesProvider).valueOrNull ?? [];
  final completed = ref.watch(completedStockBatchesProvider).valueOrNull ?? [];
  final allBatches = [...active, ...completed];
  final unpaid =
      allBatches
          .where((b) => !b.isLoanPaid && b.loanAmount > 0 && b.dueDate != null)
          .toList();
  unpaid.sort((a, b) => a.dueDate!.compareTo(b.dueDate!));
  return unpaid;
});

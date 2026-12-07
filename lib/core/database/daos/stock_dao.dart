import 'package:drift/drift.dart';
import '../app_database.dart';
import '../tables/personal_usages_table.dart';
import '../tables/stock_batches_table.dart';

part 'stock_dao.g.dart';

@DriftAccessor(tables: [StockBatches, PersonalUsages])
class StockDao extends DatabaseAccessor<AppDatabase> with _$StockDaoMixin {
  StockDao(super.db);

  Stream<List<StockBatche>> watchActiveBatches() {
    return (select(stockBatches)
          ..where((t) => t.remainingRobux.isBiggerThanValue(0))
          ..orderBy([
            (t) => OrderingTerm(expression: t.purchaseDate),
            (t) => OrderingTerm(expression: t.id),
          ]))
        .watch();
  }

  Future<List<StockBatche>> getActiveBatchesFifo() {
    return (select(stockBatches)
          ..where((t) => t.remainingRobux.isBiggerThanValue(0))
          ..orderBy([
            (t) => OrderingTerm(expression: t.purchaseDate),
            (t) => OrderingTerm(expression: t.id),
          ]))
        .get();
  }

  Stream<List<StockBatche>> watchCompletedBatches() {
    return (select(stockBatches)
          ..where((t) => t.remainingRobux.equals(0))
          ..orderBy([(t) => OrderingTerm.desc(t.purchaseDate)]))
        .watch();
  }

  Stream<StockBatche?> watchBatchById(int id) {
    return (select(stockBatches)
      ..where((t) => t.id.equals(id))).watchSingleOrNull();
  }

  Future<StockBatche?> getBatchById(int id) {
    return (select(stockBatches)
      ..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  Future<List<StockBatche>> getAllBatches() => select(stockBatches).get();

  Future<int> insertBatch(StockBatchesCompanion entry) {
    return into(stockBatches).insert(entry);
  }

  Future<bool> updateBatch(StockBatche entry) {
    return update(stockBatches).replace(entry);
  }

  Future<int> deleteBatchById(int id) {
    return (delete(stockBatches)..where((t) => t.id.equals(id))).go();
  }

  Future<void> markLoanPaid(int id) {
    return (update(stockBatches)..where(
      (t) => t.id.equals(id),
    )).write(const StockBatchesCompanion(isLoanPaid: Value(true)));
  }

  Stream<List<PersonalUsage>> watchPersonalUsages() {
    return (select(personalUsages)..orderBy([
      (t) => OrderingTerm.desc(t.usageDate),
      (t) => OrderingTerm.desc(t.id),
    ])).watch();
  }

  Future<List<PersonalUsage>> getAllPersonalUsages() =>
      select(personalUsages).get();

  Future<int> insertPersonalUsage(PersonalUsagesCompanion entry) {
    return into(personalUsages).insert(entry);
  }
}

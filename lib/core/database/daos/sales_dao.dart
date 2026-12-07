import 'package:drift/drift.dart';
import '../app_database.dart';
import '../tables/sale_batch_allocations_table.dart';
import '../tables/sales_transactions_table.dart';
import '../tables/web_orders_table.dart';

part 'sales_dao.g.dart';

@DriftAccessor(tables: [SalesTransactions, WebOrders, SaleBatchAllocations])
class SalesDao extends DatabaseAccessor<AppDatabase> with _$SalesDaoMixin {
  SalesDao(super.db);

  Stream<List<SalesTransaction>> watchAllSales() {
    return (select(salesTransactions)..orderBy([
      (t) => OrderingTerm.desc(t.saleDate),
      (t) => OrderingTerm.desc(t.id),
    ])).watch();
  }

  Future<List<SalesTransaction>> getAllSales() =>
      select(salesTransactions).get();

  Future<SalesTransaction?> getSaleById(int id) {
    return (select(salesTransactions)
      ..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  Stream<SalesTransaction?> watchSaleById(int id) {
    return (select(salesTransactions)
      ..where((t) => t.id.equals(id))).watchSingleOrNull();
  }

  Future<int> insertSale(SalesTransactionsCompanion entry) {
    return into(salesTransactions).insert(entry);
  }

  Future<int> deleteSaleById(int id) {
    return (delete(salesTransactions)..where((t) => t.id.equals(id))).go();
  }

  Future<void> markSalePaid(int id, int totalPrice) {
    return (update(salesTransactions)..where((t) => t.id.equals(id))).write(
      SalesTransactionsCompanion(
        paymentStatus: const Value('paid'),
        paidAmount: Value(totalPrice),
      ),
    );
  }

  Future<int> insertSaleAllocation(SaleBatchAllocationsCompanion entry) {
    return into(saleBatchAllocations).insert(entry);
  }

  Future<List<SaleBatchAllocation>> getAllocationsForSale(int saleId) {
    return (select(saleBatchAllocations)
      ..where((t) => t.saleId.equals(saleId))).get();
  }

  Future<List<SaleBatchAllocation>> getAllAllocations() =>
      select(saleBatchAllocations).get();

  Future<int> deleteAllocationsForSale(int saleId) {
    return (delete(saleBatchAllocations)
      ..where((t) => t.saleId.equals(saleId))).go();
  }

  // Web Orders (optional feature)
  Stream<List<WebOrder>> watchWebOrders() {
    return (select(webOrders)..orderBy([
      (t) => OrderingTerm.desc(t.orderedAt),
      (t) => OrderingTerm.desc(t.id),
    ])).watch();
  }

  Stream<WebOrder?> watchWebOrderById(int id) {
    return (select(webOrders)
      ..where((t) => t.id.equals(id))).watchSingleOrNull();
  }

  Future<List<WebOrder>> getAllWebOrders() => select(webOrders).get();

  Future<int> insertWebOrder(WebOrdersCompanion entry) {
    return into(webOrders).insert(entry);
  }

  Future<void> updateWebOrderStatus(int id, String status) {
    return (update(webOrders)..where(
      (t) => t.id.equals(id),
    )).write(WebOrdersCompanion(status: Value(status)));
  }
}

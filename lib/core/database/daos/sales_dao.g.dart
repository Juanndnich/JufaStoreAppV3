// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sales_dao.dart';

// ignore_for_file: type=lint
mixin _$SalesDaoMixin on DatabaseAccessor<AppDatabase> {
  $SalesTransactionsTable get salesTransactions =>
      attachedDatabase.salesTransactions;
  $WebOrdersTable get webOrders => attachedDatabase.webOrders;
  $SaleBatchAllocationsTable get saleBatchAllocations =>
      attachedDatabase.saleBatchAllocations;
  SalesDaoManager get managers => SalesDaoManager(this);
}

class SalesDaoManager {
  final _$SalesDaoMixin _db;
  SalesDaoManager(this._db);
  $$SalesTransactionsTableTableManager get salesTransactions =>
      $$SalesTransactionsTableTableManager(
        _db.attachedDatabase,
        _db.salesTransactions,
      );
  $$WebOrdersTableTableManager get webOrders =>
      $$WebOrdersTableTableManager(_db.attachedDatabase, _db.webOrders);
  $$SaleBatchAllocationsTableTableManager get saleBatchAllocations =>
      $$SaleBatchAllocationsTableTableManager(
        _db.attachedDatabase,
        _db.saleBatchAllocations,
      );
}

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stock_dao.dart';

// ignore_for_file: type=lint
mixin _$StockDaoMixin on DatabaseAccessor<AppDatabase> {
  $StockBatchesTable get stockBatches => attachedDatabase.stockBatches;
  $PersonalUsagesTable get personalUsages => attachedDatabase.personalUsages;
  StockDaoManager get managers => StockDaoManager(this);
}

class StockDaoManager {
  final _$StockDaoMixin _db;
  StockDaoManager(this._db);
  $$StockBatchesTableTableManager get stockBatches =>
      $$StockBatchesTableTableManager(_db.attachedDatabase, _db.stockBatches);
  $$PersonalUsagesTableTableManager get personalUsages =>
      $$PersonalUsagesTableTableManager(
        _db.attachedDatabase,
        _db.personalUsages,
      );
}

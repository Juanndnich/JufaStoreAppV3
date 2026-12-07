import 'package:drift/drift.dart';

class SaleBatchAllocations extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get saleId => integer()();
  IntColumn get batchId => integer()();
  IntColumn get robuxDeducted => integer()();
  IntColumn get revenueAllocated => integer().withDefault(const Constant(0))();
}

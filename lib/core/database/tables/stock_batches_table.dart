import 'package:drift/drift.dart';

class StockBatches extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get sourceName => text()();
  IntColumn get initialRobux => integer()();
  IntColumn get remainingRobux => integer()();
  IntColumn get soldRobux => integer().withDefault(const Constant(0))();
  IntColumn get personalUsedRobux => integer().withDefault(const Constant(0))();
  RealColumn get buyRate => real()();
  IntColumn get totalCost => integer()();

  /// 'personal', 'loan', or 'combined'
  TextColumn get fundingSource => text()();
  IntColumn get personalAmount => integer().withDefault(const Constant(0))();
  IntColumn get loanAmount => integer().withDefault(const Constant(0))();

  DateTimeColumn get purchaseDate => dateTime()();
  DateTimeColumn get loanDate => dateTime().nullable()();
  DateTimeColumn get dueDate => dateTime().nullable()();
  BoolColumn get isLoanPaid => boolean().withDefault(const Constant(false))();
  BoolColumn get isRemainderInput =>
      boolean().withDefault(const Constant(false))();

  IntColumn get revenueGenerated => integer().withDefault(const Constant(0))();
  TextColumn get notes => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

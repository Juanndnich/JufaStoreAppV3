import 'package:drift/drift.dart';

class SalesTransactions extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// 'robux' or 'premium_app'
  TextColumn get saleType => text()();
  TextColumn get productName => text()();
  TextColumn get robloxUsername => text().nullable()();
  IntColumn get robuxAmount => integer().nullable()();
  TextColumn get durationLabel => text().nullable()();
  RealColumn get sellRate => real().nullable()();
  IntColumn get totalPrice => integer()();
  IntColumn get costAmount => integer().withDefault(const Constant(0))();
  IntColumn get profitAmount => integer().withDefault(const Constant(0))();
  DateTimeColumn get saleDate => dateTime()();
  TextColumn get notes => text().nullable()();
  TextColumn get customerWhatsapp => text().nullable()();
  DateTimeColumn get expiryDate => dateTime().nullable()();

  /// 'paid' or 'unpaid'
  TextColumn get paymentStatus => text().withDefault(const Constant('paid'))();
  IntColumn get paidAmount => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

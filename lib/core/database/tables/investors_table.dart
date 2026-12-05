import 'package:drift/drift.dart';

class Investors extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  IntColumn get capitalAmount => integer()();
  TextColumn get profitShareScheme => text()();
  RealColumn get profitSharePercent => real().withDefault(const Constant(0))();
  DateTimeColumn get joinDate => dateTime()();
  DateTimeColumn get targetReturnDate => dateTime().nullable()();
  BoolColumn get isReturned => boolean().withDefault(const Constant(false))();
  TextColumn get notes => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

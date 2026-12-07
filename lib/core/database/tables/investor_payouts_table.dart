import 'package:drift/drift.dart';

class InvestorPayouts extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get investorId => integer()();
  IntColumn get amount => integer()();
  DateTimeColumn get payoutDate => dateTime()();
  TextColumn get notes => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

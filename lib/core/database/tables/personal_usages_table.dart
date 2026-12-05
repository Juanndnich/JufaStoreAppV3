import 'package:drift/drift.dart';

class PersonalUsages extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get robuxAmount => integer()();
  TextColumn get purpose => text()();
  DateTimeColumn get usageDate => dateTime()();
  IntColumn get batchId => integer().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

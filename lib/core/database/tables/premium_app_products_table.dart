import 'package:drift/drift.dart';

class PremiumAppProducts extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get appName => text()();
  TextColumn get durationLabel => text()();
  IntColumn get buyPrice => integer()();
  IntColumn get sellPrice => integer()();
  TextColumn get notes => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

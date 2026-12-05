import 'package:drift/drift.dart';

class WebOrders extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get orderCode => text()();
  TextColumn get customerName => text()();
  TextColumn get whatsappNumber => text()();

  /// 'robux' or 'premium_app'
  TextColumn get orderType => text()();
  TextColumn get productName => text()();
  IntColumn get robuxAmount => integer().nullable()();
  IntColumn get totalPrice => integer()();

  /// 'pending', 'completed', or 'cancelled'
  TextColumn get status => text().withDefault(const Constant('pending'))();
  DateTimeColumn get orderedAt => dateTime()();
  TextColumn get notes => text().nullable()();
}

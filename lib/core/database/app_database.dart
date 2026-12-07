import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'daos/investor_dao.dart';
import 'daos/notification_dao.dart';
import 'daos/premium_app_dao.dart';
import 'daos/sales_dao.dart';
import 'daos/stock_dao.dart';
import 'tables/app_notifications_table.dart';
import 'tables/investor_payouts_table.dart';
import 'tables/investors_table.dart';
import 'tables/personal_usages_table.dart';
import 'tables/premium_app_products_table.dart';
import 'tables/sale_batch_allocations_table.dart';
import 'tables/sales_transactions_table.dart';
import 'tables/stock_batches_table.dart';
import 'tables/web_orders_table.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    StockBatches,
    PersonalUsages,
    SalesTransactions,
    WebOrders,
    Investors,
    InvestorPayouts,
    AppNotifications,
    PremiumAppProducts,
    SaleBatchAllocations,
  ],
  daos: [StockDao, SalesDao, InvestorDao, NotificationDao, PremiumAppDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.createTable(investors);
      }
      if (from < 3) {
        await m.createTable(appNotifications);
      }
      if (from < 4) {
        await m.createTable(premiumAppProducts);
        await m.createTable(saleBatchAllocations);
      }
      if (from < 5) {
        await m.addColumn(
          salesTransactions,
          salesTransactions.customerWhatsapp,
        );
        await m.addColumn(salesTransactions, salesTransactions.expiryDate);
        await m.addColumn(salesTransactions, salesTransactions.paymentStatus);
        await m.addColumn(salesTransactions, salesTransactions.paidAmount);
        await m.createTable(investorPayouts);
        await customStatement(
          "UPDATE sales_transactions SET paid_amount = total_price WHERE payment_status = 'paid' AND paid_amount = 0",
        );
      }
    },
  );

  static QueryExecutor _openConnection() {
    return driftDatabase(name: 'jufa_store_v3_db');
  }

  Future<void> clearAllTables() async {
    await transaction(() async {
      await delete(stockBatches).go();
      await delete(personalUsages).go();
      await delete(salesTransactions).go();
      await delete(webOrders).go();
      await delete(investors).go();
      await delete(investorPayouts).go();
      await delete(appNotifications).go();
      await delete(premiumAppProducts).go();
      await delete(saleBatchAllocations).go();
    });
  }
}

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

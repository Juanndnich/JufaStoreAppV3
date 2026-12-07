import 'package:drift/drift.dart';
import '../app_database.dart';
import '../tables/investor_payouts_table.dart';
import '../tables/investors_table.dart';

part 'investor_dao.g.dart';

@DriftAccessor(tables: [Investors, InvestorPayouts])
class InvestorDao extends DatabaseAccessor<AppDatabase>
    with _$InvestorDaoMixin {
  InvestorDao(super.db);

  Stream<List<Investor>> watchAllInvestors() {
    return (select(investors)..orderBy([
      (t) => OrderingTerm(expression: t.isReturned),
      (t) => OrderingTerm.desc(t.joinDate),
      (t) => OrderingTerm.desc(t.id),
    ])).watch();
  }

  Future<List<Investor>> getAllInvestors() => select(investors).get();

  Future<int> insertInvestor(InvestorsCompanion entry) =>
      into(investors).insert(entry);

  Future<void> markReturned(int id) {
    return (update(investors)..where(
      (t) => t.id.equals(id),
    )).write(const InvestorsCompanion(isReturned: Value(true)));
  }

  Future<int> deleteInvestorById(int id) async {
    return transaction(() async {
      await (delete(investorPayouts)
        ..where((t) => t.investorId.equals(id))).go();
      return (delete(investors)..where((t) => t.id.equals(id))).go();
    });
  }

  Stream<List<InvestorPayout>> watchAllPayouts() {
    return (select(investorPayouts)..orderBy([
      (t) => OrderingTerm.desc(t.payoutDate),
      (t) => OrderingTerm.desc(t.id),
    ])).watch();
  }

  Future<List<InvestorPayout>> getAllPayouts() => select(investorPayouts).get();

  Future<int> insertPayout(InvestorPayoutsCompanion entry) =>
      into(investorPayouts).insert(entry);

  Future<int> deletePayoutById(int id) {
    return (delete(investorPayouts)..where((t) => t.id.equals(id))).go();
  }
}

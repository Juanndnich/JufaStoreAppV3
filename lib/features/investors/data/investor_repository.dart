import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/app_database.dart';

class InvestorRepository {
  InvestorRepository(this._db);

  final AppDatabase _db;

  Stream<List<Investor>> watchAllInvestors() =>
      _db.investorDao.watchAllInvestors();

  Stream<List<InvestorPayout>> watchAllPayouts() =>
      _db.investorDao.watchAllPayouts();

  Future<int> addInvestor({
    required String name,
    required int capitalAmount,
    required String profitShareScheme,
    required double profitSharePercent,
    required DateTime joinDate,
    DateTime? targetReturnDate,
    String? notes,
  }) {
    return _db.investorDao.insertInvestor(
      InvestorsCompanion.insert(
        name: name.trim(),
        capitalAmount: capitalAmount,
        profitShareScheme: profitShareScheme.trim(),
        profitSharePercent: Value(profitSharePercent),
        joinDate: joinDate,
        targetReturnDate: Value(targetReturnDate),
        notes: Value(notes?.trim().isEmpty == true ? null : notes?.trim()),
      ),
    );
  }

  Future<int> recordPayout({
    required int investorId,
    required int amount,
    required DateTime payoutDate,
    String? notes,
  }) {
    return _db.investorDao.insertPayout(
      InvestorPayoutsCompanion.insert(
        investorId: investorId,
        amount: amount,
        payoutDate: payoutDate,
        notes: Value(notes?.trim().isEmpty == true ? null : notes?.trim()),
      ),
    );
  }

  Future<void> deletePayout(int id) => _db.investorDao.deletePayoutById(id);

  Future<void> markReturned(int id) => _db.investorDao.markReturned(id);

  Future<void> deleteInvestor(int id) => _db.investorDao.deleteInvestorById(id);
}

final investorRepositoryProvider = Provider<InvestorRepository>((ref) {
  return InvestorRepository(ref.watch(appDatabaseProvider));
});

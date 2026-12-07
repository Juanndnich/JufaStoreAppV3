import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/database/app_database.dart';
import '../../data/investor_repository.dart';

final allInvestorsProvider = StreamProvider<List<Investor>>((ref) {
  return ref.watch(investorRepositoryProvider).watchAllInvestors();
});

final allInvestorPayoutsProvider = StreamProvider<List<InvestorPayout>>((ref) {
  return ref.watch(investorRepositoryProvider).watchAllPayouts();
});

final activeInvestorsCountProvider = Provider<int>((ref) {
  final list = ref.watch(allInvestorsProvider).valueOrNull ?? [];
  return list.where((i) => !i.isReturned).length;
});

final totalActiveInvestorCapitalProvider = Provider<int>((ref) {
  final list = ref.watch(allInvestorsProvider).valueOrNull ?? [];
  return list
      .where((i) => !i.isReturned)
      .fold<int>(0, (sum, i) => sum + i.capitalAmount);
});

final estimatedInvestorShareProvider = Provider<int>((ref) {
  final list = ref.watch(allInvestorsProvider).valueOrNull ?? [];
  return list
      .where((i) => !i.isReturned)
      .fold<int>(
        0,
        (sum, i) =>
            sum + ((i.capitalAmount * i.profitSharePercent) / 100).round(),
      );
});

final totalInvestorPayoutsProvider = Provider<int>((ref) {
  final payouts = ref.watch(allInvestorPayoutsProvider).valueOrNull ?? [];
  return payouts.fold<int>(0, (sum, p) => sum + p.amount);
});

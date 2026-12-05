import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/preferences_service.dart';
import '../../../sales/presentation/controllers/sales_controller.dart';

class TrendBarPoint {
  const TrendBarPoint({required this.label, required this.amount});

  final String label;
  final int amount;
}

class TrendFilter {
  const TrendFilter({required this.date, required this.isMonthly});

  final DateTime date;
  final bool isMonthly;
}

final dashboardSellRateProvider = StateProvider<double>((ref) {
  return ref.watch(preferencesServiceProvider).sellRate;
});

final dashboardTrendFilterProvider = StateProvider<TrendFilter>((ref) {
  return TrendFilter(date: DateTime.now(), isMonthly: false);
});

final dashboardTrendDataProvider = Provider<List<TrendBarPoint>>((ref) {
  final filter = ref.watch(dashboardTrendFilterProvider);
  final sales = ref.watch(allSalesProvider).valueOrNull ?? [];

  if (!filter.isMonthly) {
    // Daily breakdown in 7 time buckets (00-09, 09-12, 12-15, 15-18, 18-20, 20-22, 22-24)
    const labels = ['09', '12', '15', '18', '20', '21', '22'];
    final sums = List<int>.filled(7, 0);
    for (final s in sales) {
      if (s.saleDate.year == filter.date.year &&
          s.saleDate.month == filter.date.month &&
          s.saleDate.day == filter.date.day) {
        final h = s.saleDate.hour;
        final idx =
            h < 10
                ? 0
                : h < 13
                ? 1
                : h < 16
                ? 2
                : h < 19
                ? 3
                : h < 20
                ? 4
                : h < 22
                ? 5
                : 6;
        sums[idx] += s.totalPrice;
      }
    }
    return List.generate(
      7,
      (i) => TrendBarPoint(label: labels[i], amount: sums[i]),
    );
  } else {
    // Monthly breakdown into 4 weeks
    const labels = ['M1', 'M2', 'M3', 'M4'];
    final sums = List<int>.filled(4, 0);
    for (final s in sales) {
      if (s.saleDate.year == filter.date.year &&
          s.saleDate.month == filter.date.month) {
        final weekIdx = ((s.saleDate.day - 1) ~/ 8).clamp(0, 3);
        sums[weekIdx] += s.totalPrice;
      }
    }
    return List.generate(
      4,
      (i) => TrendBarPoint(label: labels[i], amount: sums[i]),
    );
  }
});

final dashboardTrendTotalProvider = Provider<int>((ref) {
  final points = ref.watch(dashboardTrendDataProvider);
  return points.fold<int>(0, (sum, p) => sum + p.amount);
});

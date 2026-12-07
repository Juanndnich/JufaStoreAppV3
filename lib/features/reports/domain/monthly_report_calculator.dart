class MonthlySaleItem {
  const MonthlySaleItem({
    required this.saleType,
    required this.totalPrice,
    required this.costAmount,
    required this.profitAmount,
    required this.saleDate,
    required this.paymentStatus,
    required this.paidAmount,
  });

  final String saleType;
  final int totalPrice;
  final int costAmount;
  final int profitAmount;
  final DateTime saleDate;
  final String paymentStatus;
  final int paidAmount;
}

class MonthlyReportSummary {
  const MonthlyReportSummary({
    required this.year,
    required this.month,
    required this.transactionCount,
    required this.robuxRevenue,
    required this.robuxCost,
    required this.robuxProfit,
    required this.premiumRevenue,
    required this.premiumCost,
    required this.premiumProfit,
    required this.totalRevenue,
    required this.totalCost,
    required this.netProfit,
    required this.prevMonthProfit,
    required this.personalUsageRobux,
    required this.unpaidReceivablesMonth,
    required this.investorPayoutsMonth,
    required this.activeLoanObligation,
    required this.activeInvestorCapital,
  });

  final int year;
  final int month;
  final int transactionCount;
  final int robuxRevenue;
  final int robuxCost;
  final int robuxProfit;
  final int premiumRevenue;
  final int premiumCost;
  final int premiumProfit;
  final int totalRevenue;
  final int totalCost;
  final int netProfit;
  final int prevMonthProfit;
  final int personalUsageRobux;
  final int unpaidReceivablesMonth;
  final int investorPayoutsMonth;
  final int activeLoanObligation;
  final int activeInvestorCapital;

  /// Percentage change vs previous month. Null when previous month profit was 0.
  double? get profitGrowthPercent {
    if (prevMonthProfit == 0) return null;
    return ((netProfit - prevMonthProfit) / prevMonthProfit.abs()) * 100;
  }

  int get netProfitAfterInvestorPayouts => netProfit - investorPayoutsMonth;
}

class MonthlyReportCalculator {
  const MonthlyReportCalculator._();

  static MonthlyReportSummary compute({
    required int year,
    required int month,
    required List<MonthlySaleItem> sales,
    required int personalUsageRobux,
    required int investorPayoutsMonth,
    required int activeLoanObligation,
    required int activeInvestorCapital,
  }) {
    final prevDate = DateTime(year, month - 1, 1);

    int txCount = 0;
    int robuxRev = 0;
    int robuxCost = 0;
    int robuxProfit = 0;
    int premRev = 0;
    int premCost = 0;
    int premProfit = 0;
    int unpaidMonth = 0;
    int prevProfit = 0;

    for (final s in sales) {
      if (s.saleDate.year == year && s.saleDate.month == month) {
        txCount++;
        if (s.saleType == 'robux') {
          robuxRev += s.totalPrice;
          robuxCost += s.costAmount;
          robuxProfit += s.profitAmount;
        } else {
          premRev += s.totalPrice;
          premCost += s.costAmount;
          premProfit += s.profitAmount;
        }
        if (s.paymentStatus == 'unpaid' && s.totalPrice > s.paidAmount) {
          unpaidMonth += (s.totalPrice - s.paidAmount);
        }
      } else if (s.saleDate.year == prevDate.year &&
          s.saleDate.month == prevDate.month) {
        prevProfit += s.profitAmount;
      }
    }

    return MonthlyReportSummary(
      year: year,
      month: month,
      transactionCount: txCount,
      robuxRevenue: robuxRev,
      robuxCost: robuxCost,
      robuxProfit: robuxProfit,
      premiumRevenue: premRev,
      premiumCost: premCost,
      premiumProfit: premProfit,
      totalRevenue: robuxRev + premRev,
      totalCost: robuxCost + premCost,
      netProfit: robuxProfit + premProfit,
      prevMonthProfit: prevProfit,
      personalUsageRobux: personalUsageRobux,
      unpaidReceivablesMonth: unpaidMonth,
      investorPayoutsMonth: investorPayoutsMonth,
      activeLoanObligation: activeLoanObligation,
      activeInvestorCapital: activeInvestorCapital,
    );
  }
}

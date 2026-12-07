class CalculatorResult {
  const CalculatorResult({
    required this.robux,
    required this.grossRobuxWithTax,
    required this.sellPrice,
    required this.modalCost,
    required this.grossProfit,
    required this.ratePerRobux,
  });

  final int robux;
  final int grossRobuxWithTax;
  final int sellPrice;
  final int modalCost;
  final int grossProfit;
  final double ratePerRobux;
}

class RobuxCalculatorEngine {
  const RobuxCalculatorEngine._();

  /// Mode 1: Uang -> Robux
  static CalculatorResult moneyToRobux({
    required int money,
    required double sellRate,
    required double avgBuyRate,
    required bool includeGamepassTax,
  }) {
    if (money <= 0 || sellRate <= 0) {
      return const CalculatorResult(
        robux: 0,
        grossRobuxWithTax: 0,
        sellPrice: 0,
        modalCost: 0,
        grossProfit: 0,
        ratePerRobux: 0,
      );
    }
    final robux = (money / sellRate).floor();
    if (robux <= 0) {
      return CalculatorResult(
        robux: 0,
        grossRobuxWithTax: 0,
        sellPrice: 0,
        modalCost: 0,
        grossProfit: 0,
        ratePerRobux: sellRate,
      );
    }
    final grossRobux = includeGamepassTax ? ((robux * 10) + 6) ~/ 7 : robux;
    final modalCost = (grossRobux * avgBuyRate).round();
    final profit = money - modalCost;
    return CalculatorResult(
      robux: robux,
      grossRobuxWithTax: grossRobux,
      sellPrice: money,
      modalCost: modalCost,
      grossProfit: profit,
      ratePerRobux: sellRate,
    );
  }

  /// Mode 2: Robux -> Uang
  static CalculatorResult robuxToMoney({
    required int robux,
    required double sellRate,
    required double avgBuyRate,
    required bool includeGamepassTax,
  }) {
    if (robux <= 0 || sellRate <= 0) {
      return const CalculatorResult(
        robux: 0,
        grossRobuxWithTax: 0,
        sellPrice: 0,
        modalCost: 0,
        grossProfit: 0,
        ratePerRobux: 0,
      );
    }
    final grossRobux = includeGamepassTax ? ((robux * 10) + 6) ~/ 7 : robux;
    final sellPrice = (robux * sellRate).round();
    final modalCost = (grossRobux * avgBuyRate).round();
    final profit = sellPrice - modalCost;
    return CalculatorResult(
      robux: robux,
      grossRobuxWithTax: grossRobux,
      sellPrice: sellPrice,
      modalCost: modalCost,
      grossProfit: profit,
      ratePerRobux: sellRate,
    );
  }

  /// Mode 3: Cari Rate Jual per 1 Robux
  static CalculatorResult findSellRate({
    required int robux,
    required int sellPrice,
    required double avgBuyRate,
  }) {
    if (robux <= 0 || sellPrice <= 0) {
      return const CalculatorResult(
        robux: 0,
        grossRobuxWithTax: 0,
        sellPrice: 0,
        modalCost: 0,
        grossProfit: 0,
        ratePerRobux: 0,
      );
    }
    final rate = sellPrice / robux;
    final modalCost = (robux * avgBuyRate).round();
    final profit = sellPrice - modalCost;
    return CalculatorResult(
      robux: robux,
      grossRobuxWithTax: robux,
      sellPrice: sellPrice,
      modalCost: modalCost,
      grossProfit: profit,
      ratePerRobux: rate,
    );
  }
}

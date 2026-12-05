import 'package:flutter_test/flutter_test.dart';
import 'package:jufa_store/core/utils/pin_hasher.dart';
import 'package:jufa_store/features/calculator/presentation/controllers/calculator_controller.dart';

void main() {
  group('RobuxCalculatorEngine', () {
    test('Mode 1: Uang -> Robux tanpa pajak Gamepass', () {
      final res = RobuxCalculatorEngine.moneyToRobux(
        money: 70000,
        sellRate: 140,
        avgBuyRate: 100,
        includeGamepassTax: false,
      );
      expect(res.robux, 500);
      expect(res.grossRobuxWithTax, 500);
      expect(res.modalCost, 50000);
      expect(res.grossProfit, 20000);
    });

    test('Mode 2: Robux -> Uang dengan pajak Gamepass 30%', () {
      final res = RobuxCalculatorEngine.robuxToMoney(
        robux: 700,
        sellRate: 140,
        avgBuyRate: 100,
        includeGamepassTax: true,
      );
      expect(res.robux, 700);
      expect(res.grossRobuxWithTax, 1000);
      expect(res.sellPrice, 98000);
      expect(res.modalCost, 100000);
      expect(res.grossProfit, -2000);
    });

    test('Mode 3: Cari Rate Jual per 1 Robux', () {
      final res = RobuxCalculatorEngine.findSellRate(
        robux: 500,
        sellPrice: 75000,
        avgBuyRate: 105,
      );
      expect(res.ratePerRobux, 150);
      expect(res.modalCost, 52500);
      expect(res.grossProfit, 22500);
    });
  });

  group('PinHasher', () {
    test('Hashes and verifies 6-digit PIN accurately', () {
      final hashed = PinHasher.hash('123456');
      expect(PinHasher.verify('123456', hashed), isTrue);
      expect(PinHasher.verify('654321', hashed), isFalse);
    });
  });
}

import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jufa_store/core/utils/pin_hasher.dart';
import 'package:jufa_store/features/app_update/domain/app_release_model.dart';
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

    test('Mode 1: Uang < Rate Jual menghasilkan 0 R\$ dan profit 0', () {
      final res = RobuxCalculatorEngine.moneyToRobux(
        money: 50,
        sellRate: 140,
        avgBuyRate: 100,
        includeGamepassTax: false,
      );
      expect(res.robux, 0);
      expect(res.sellPrice, 0);
      expect(res.grossProfit, 0);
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
    test('Hashes v2 and verifies 6-digit PIN accurately', () {
      final hashed = PinHasher.hash('123456');
      expect(hashed.startsWith('v2:'), isTrue);
      expect(PinHasher.isLegacyHash(hashed), isFalse);
      expect(PinHasher.verify('123456', hashed), isTrue);
      expect(PinHasher.verify('654321', hashed), isFalse);
    });

    test('Verifies legacy v1 hash for smooth upgrade from v1.0.0', () {
      final legacyHash =
          sha256.convert(utf8.encode('jufa_store_pin_v3_salt:123456')).toString();
      expect(PinHasher.isLegacyHash(legacyHash), isTrue);
      expect(PinHasher.verify('123456', legacyHash), isTrue);
      expect(PinHasher.verify('000000', legacyHash), isFalse);
    });
  });

  group('AppReleaseModel', () {
    test('Cleans GitHub markdown headings & full changelog boilerplate', () {
      const model = AppReleaseModel(
        tagName: 'v1.0.1',
        cleanVersion: '1.0.1',
        releaseNotes: '''
## What's Changed
- **Perbaikan** sistem auto-update
* Fix `Light Mode` kontras teks
**Full Changelog**: https://github.com/Juanndnich/JufaStoreAppV3/compare/v1.0.0...v1.0.1
''',
        publishedAt: null,
        apkDownloadUrl: null,
        apkSizeBytes: 0,
        apkFileName: 'jufa-store-v1.0.1.apk',
      );
      expect(model.changelogLines, [
        'Perbaikan sistem auto-update',
        'Fix Light Mode kontras teks',
      ]);
    });
  });
}

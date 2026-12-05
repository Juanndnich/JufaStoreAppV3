import 'package:flutter_test/flutter_test.dart';
import 'package:jufa_store/core/services/preferences_service.dart';
import 'package:jufa_store/core/utils/currency_formatter.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test(
    'Clean Start: semua pengaturan default bersih/nol tanpa dummy',
    () async {
      SharedPreferences.setMockInitialValues({});
      final raw = await SharedPreferences.getInstance();
      final prefs = PreferencesService(raw);

      expect(prefs.isOnboardingDone, isFalse);
      expect(prefs.profileName, isEmpty);
      expect(prefs.sellRate, 0);
      expect(prefs.isWebIntegrationEnabled, isFalse);
      expect(prefs.apiEndpoint, isEmpty);
    },
  );

  test('CurrencyFormatter formats Rupiah & Robux accurately', () {
    expect(CurrencyFormatter.rupiah(1485000), 'Rp 1.485.000');
    expect(CurrencyFormatter.rupiah(342000, showPlus: true), '+Rp 342.000');
    expect(CurrencyFormatter.robux(8850), '8.850 R\$');
    expect(CurrencyFormatter.robux(500, showMinus: true), '-500 R\$');
  });
}

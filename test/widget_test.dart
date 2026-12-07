import 'package:flutter_test/flutter_test.dart';
import 'package:jufa_store/core/services/preferences_service.dart';
import 'package:jufa_store/core/theme/app_theme_ext.dart';
import 'package:jufa_store/core/utils/currency_formatter.dart';
import 'package:jufa_store/features/stock/domain/stock_batch_model.dart';
import 'package:material_ui/material_ui.dart';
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

  test('CurrencyFormatter.parseDouble handles decimal dots, commas, and thousands', () {
    expect(CurrencyFormatter.parseDouble('145.5'), 145.5);
    expect(CurrencyFormatter.parseDouble('10.25'), 10.25);
    expect(CurrencyFormatter.parseDouble('145,5'), 145.5);
    expect(CurrencyFormatter.parseDouble('0.125'), 0.125);
    expect(CurrencyFormatter.parseDouble('1.500.000'), 1500000);
    expect(CurrencyFormatter.parseDouble('1.500,50'), 1500.5);
    expect(CurrencyFormatter.parseDouble('1.500'), 1500);
  });

  test('JufaAccentTheme lerp and gradient work cleanly', () {
    const a = JufaAccentTheme(
      accent1: Color(0xFFB4F053),
      accent2: Color(0xFF38BDF8),
      gradientEnabled: true,
    );
    const b = JufaAccentTheme(
      accent1: Color(0xFF1D4ED8),
      accent2: Color(0xFFA78BFA),
      gradientEnabled: false,
    );
    expect(a.gradient.colors, [a.accent1, a.accent2]);
    expect(a.lerp(b, 0.0).gradientEnabled, isTrue);
    expect(a.lerp(b, 1.0).gradientEnabled, isFalse);
  });

  test('FifoDeductionResult preserves batch slices for automatic restore', () {
    const res = FifoDeductionResult(
      totalCost: 50000,
      deductedRobux: 500,
      primaryBatchId: 1,
      slices: [
        BatchDeductionSlice(
          batchId: 1,
          robuxDeducted: 300,
          revenueAllocated: 42000,
        ),
        BatchDeductionSlice(
          batchId: 2,
          robuxDeducted: 200,
          revenueAllocated: 28000,
        ),
      ],
    );
    expect(res.slices.length, 2);
    expect(
      res.slices.fold<int>(0, (s, e) => s + e.robuxDeducted),
      res.deductedRobux,
    );
  });
}

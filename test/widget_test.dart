import 'package:flutter_test/flutter_test.dart';
import 'package:jufa_store/core/services/preferences_service.dart';
import 'package:jufa_store/core/theme/app_theme_ext.dart';
import 'package:jufa_store/core/utils/currency_formatter.dart';
import 'package:jufa_store/core/utils/duration_parser.dart';
import 'package:jufa_store/features/reports/domain/monthly_report_calculator.dart';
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
      expect(prefs.isBiometricEnabled, isFalse);
      expect(prefs.lowStockThreshold, 1000);
    },
  );

  test('CurrencyFormatter formats Rupiah & Robux accurately', () {
    expect(CurrencyFormatter.rupiah(1485000), 'Rp 1.485.000');
    expect(CurrencyFormatter.rupiah(342000, showPlus: true), '+Rp 342.000');
    expect(CurrencyFormatter.robux(8850), '8.850 R\$');
    expect(CurrencyFormatter.robux(500, showMinus: true), '-500 R\$');
  });

  test(
    'CurrencyFormatter.parseDouble handles decimal dots, commas, and thousands',
    () {
      expect(CurrencyFormatter.parseDouble('145.5'), 145.5);
      expect(CurrencyFormatter.parseDouble('10.25'), 10.25);
      expect(CurrencyFormatter.parseDouble('145,5'), 145.5);
      expect(CurrencyFormatter.parseDouble('0.125'), 0.125);
      expect(CurrencyFormatter.parseDouble('1.500.000'), 1500000);
      expect(CurrencyFormatter.parseDouble('1.500,50'), 1500.5);
      expect(CurrencyFormatter.parseDouble('1.500'), 1500);
    },
  );

  test('DurationParser parses Indonesian & English durations and WA numbers', () {
    expect(DurationParser.parseToDuration('1 Bulan'), const Duration(days: 30));
    expect(DurationParser.parseToDuration('7 Hari'), const Duration(days: 7));
    expect(DurationParser.parseToDuration('2 Minggu'), const Duration(days: 14));
    expect(DurationParser.parseToDuration('1 Tahun'), const Duration(days: 365));
    expect(DurationParser.parseToDuration('Lifetime'), isNull);

    final start = DateTime(2026, 12, 1, 14, 30);
    expect(
      DurationParser.computeExpiryDate(start, '1 Bulan'),
      DateTime(2026, 12, 31),
    );
    expect(
      DurationParser.normalizeWhatsappNumber('0812-3456-7890'),
      '6281234567890',
    );
    expect(
      DurationParser.normalizeWhatsappNumber('+62 812 3456 7890'),
      '6281234567890',
    );
  });

  test('MonthlyReportCalculator computes profit, growth, and kasbon accurately', () {
    final summary = MonthlyReportCalculator.compute(
      year: 2026,
      month: 12,
      sales: [
        MonthlySaleItem(
          saleType: 'robux',
          totalPrice: 200000,
          costAmount: 140000,
          profitAmount: 60000,
          saleDate: DateTime(2026, 12, 5),
          paymentStatus: 'paid',
          paidAmount: 200000,
        ),
        MonthlySaleItem(
          saleType: 'premium_app',
          totalPrice: 50000,
          costAmount: 20000,
          profitAmount: 30000,
          saleDate: DateTime(2026, 12, 6),
          paymentStatus: 'unpaid',
          paidAmount: 15000,
        ),
        MonthlySaleItem(
          saleType: 'robux',
          totalPrice: 150000,
          costAmount: 100000,
          profitAmount: 50000,
          saleDate: DateTime(2026, 11, 20),
          paymentStatus: 'paid',
          paidAmount: 150000,
        ),
      ],
      personalUsageRobux: 300,
      investorPayoutsMonth: 10000,
      activeLoanObligation: 300000,
      activeInvestorCapital: 500000,
    );

    expect(summary.transactionCount, 2);
    expect(summary.totalRevenue, 250000);
    expect(summary.totalCost, 160000);
    expect(summary.netProfit, 90000);
    expect(summary.netProfitAfterInvestorPayouts, 80000);
    expect(summary.unpaidReceivablesMonth, 35000);
    expect(summary.profitGrowthPercent, closeTo(80.0, 0.01));
    expect(summary.personalUsageRobux, 300);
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

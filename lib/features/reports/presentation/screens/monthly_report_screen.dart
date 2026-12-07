import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/services/preferences_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_ext.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/ui_feedback.dart';
import '../../../../core/widgets/dark_alert_dialog.dart';
import '../../../../core/widgets/micro_badge.dart';
import '../../../../core/widgets/primary_lime_button.dart';
import '../../../../core/widgets/surface_card.dart';
import '../../../investors/presentation/controllers/investor_controller.dart';
import '../../../sales/presentation/controllers/sales_controller.dart';
import '../../../stock/presentation/controllers/stock_controller.dart';
import '../../domain/monthly_report_calculator.dart';

class MonthlyReportScreen extends ConsumerStatefulWidget {
  const MonthlyReportScreen({super.key});

  @override
  ConsumerState<MonthlyReportScreen> createState() =>
      _MonthlyReportScreenState();
}

class _MonthlyReportScreenState extends ConsumerState<MonthlyReportScreen> {
  late DateTime _selectedMonth;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedMonth = DateTime(now.year, now.month, 1);
  }

  void _shiftMonth(int delta) {
    UiFeedback.softClick();
    setState(() {
      _selectedMonth = DateTime(
        _selectedMonth.year,
        _selectedMonth.month + delta,
        1,
      );
    });
  }

  String _escapeCsv(String value) {
    final clean = value.replaceAll('"', '""');
    return '"$clean"';
  }

  Future<void> _shareSummaryText(MonthlyReportSummary report) async {
    final store = ref.read(preferencesServiceProvider).storeName;
    final monthName = DateFormatter.monthYear(_selectedMonth);
    final buf =
        StringBuffer()
          ..writeln('*LAPORAN LABA RUGI — $store*')
          ..writeln('Periode: $monthName')
          ..writeln('------------------------')
          ..writeln('Total Transaksi: ${report.transactionCount}')
          ..writeln(
            'Omzet Robux: ${CurrencyFormatter.rupiah(report.robuxRevenue)}',
          )
          ..writeln(
            'Omzet App Premium: ${CurrencyFormatter.rupiah(report.premiumRevenue)}',
          )
          ..writeln(
            'Total Omzet: ${CurrencyFormatter.rupiah(report.totalRevenue)}',
          )
          ..writeln('------------------------')
          ..writeln(
            'Modal FIFO Robux: -${CurrencyFormatter.rupiah(report.robuxCost)}',
          )
          ..writeln(
            'Modal Supplier App: -${CurrencyFormatter.rupiah(report.premiumCost)}',
          )
          ..writeln(
            '*Laba Kotor Penjualan: ${CurrencyFormatter.rupiah(report.netProfit, showPlus: true)}*',
          )
          ..writeln(
            'Bagi Hasil Investor Dibayar: -${CurrencyFormatter.rupiah(report.investorPayoutsMonth)}',
          )
          ..writeln(
            '*Laba Bersih Akhir: ${CurrencyFormatter.rupiah(report.netProfitAfterInvestorPayouts, showPlus: true)}*',
          )
          ..writeln('------------------------')
          ..writeln(
            'Penggunaan Pribadi: ${CurrencyFormatter.robux(report.personalUsageRobux)}',
          )
          ..writeln(
            'Piutang Belum Lunas: ${CurrencyFormatter.rupiah(report.unpaidReceivablesMonth)}',
          )
          ..writeln(
            'Kewajiban Pinjaman + Investor: ${CurrencyFormatter.rupiah(report.activeLoanObligation + report.activeInvestorCapital)}',
          );

    await SharePlus.instance.share(ShareParams(text: buf.toString()));
  }

  Future<void> _exportMonthCsv(List<SalesTransaction> allSales) async {
    final monthSales =
        allSales
            .where(
              (s) =>
                  s.saleDate.year == _selectedMonth.year &&
                  s.saleDate.month == _selectedMonth.month,
            )
            .toList();
    if (monthSales.isEmpty) {
      await DarkAlertDialog.showMessage(
        context,
        title: 'Belum Ada Transaksi',
        message:
            'Tidak ada transaksi pada periode ${DateFormatter.monthYear(_selectedMonth)} untuk diekspor.',
        tone: AlertTone.warning,
      );
      return;
    }

    final csv = StringBuffer(
      'Tanggal,Kategori,Produk,Akun/Durasi,Harga Jual,Modal,Laba,Status,Terbayar,WA\n',
    );
    for (final s in monthSales) {
      csv.writeln(
        [
          _escapeCsv(DateFormatter.dateTime(s.saleDate)),
          _escapeCsv(s.saleType == 'robux' ? 'Robux' : 'App Premium'),
          _escapeCsv(s.productName),
          _escapeCsv(s.robloxUsername ?? s.durationLabel ?? ''),
          s.totalPrice,
          s.costAmount,
          s.profitAmount,
          _escapeCsv(s.paymentStatus == 'unpaid' ? 'Belum Lunas' : 'Lunas'),
          s.paidAmount,
          _escapeCsv(s.customerWhatsapp ?? ''),
        ].join(','),
      );
    }

    final dir = await getTemporaryDirectory();
    final tag =
        '${_selectedMonth.year}-${_selectedMonth.month.toString().padLeft(2, '0')}';
    final file = File('${dir.path}/jufa_laporan_$tag.csv');
    await file.writeAsString(csv.toString());
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path)],
        text: 'Laporan CSV Jufa Store — ${DateFormatter.monthYear(_selectedMonth)}',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final allSales = ref.watch(allSalesProvider).valueOrNull ?? [];
    final personalUsages = ref.watch(personalUsagesProvider).valueOrNull ?? [];
    final unpaidLoanBatches = ref.watch(unpaidLoanBatchesProvider);
    final activeInvestorCapital = ref.watch(totalActiveInvestorCapitalProvider);
    final allPayouts = ref.watch(allInvestorPayoutsProvider).valueOrNull ?? [];

    final personalUsageRobux = personalUsages
        .where(
          (u) =>
              u.usageDate.year == _selectedMonth.year &&
              u.usageDate.month == _selectedMonth.month,
        )
        .fold<int>(0, (sum, u) => sum + u.robuxAmount);

    final investorPayoutsMonth = allPayouts
        .where(
          (p) =>
              p.payoutDate.year == _selectedMonth.year &&
              p.payoutDate.month == _selectedMonth.month,
        )
        .fold<int>(0, (sum, p) => sum + p.amount);

    final activeLoanObligation = unpaidLoanBatches.fold<int>(
      0,
      (sum, b) => sum + b.loanAmount,
    );

    final report = MonthlyReportCalculator.compute(
      year: _selectedMonth.year,
      month: _selectedMonth.month,
      sales:
          allSales
              .map(
                (s) => MonthlySaleItem(
                  saleType: s.saleType,
                  totalPrice: s.totalPrice,
                  costAmount: s.costAmount,
                  profitAmount: s.profitAmount,
                  saleDate: s.saleDate,
                  paymentStatus: s.paymentStatus,
                  paidAmount: s.paidAmount,
                ),
              )
              .toList(),
      personalUsageRobux: personalUsageRobux,
      investorPayoutsMonth: investorPayoutsMonth,
      activeLoanObligation: activeLoanObligation,
      activeInvestorCapital: activeInvestorCapital,
    );

    final growth = report.profitGrowthPercent;
    final growthLabel =
        growth == null
            ? 'Periode pertama'
            : '${growth >= 0 ? '+' : ''}${growth.toStringAsFixed(1)}% vs bln lalu';

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft, size: 20),
          onPressed: () => context.pop(),
        ),
        title: const Text('Laporan Bulanan'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            // Month Switcher
            SurfaceCard(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(LucideIcons.chevronLeft, size: 18),
                    onPressed: () => _shiftMonth(-1),
                  ),
                  Column(
                    children: [
                      Text(
                        DateFormatter.monthYear(_selectedMonth),
                        style: AppTypography.cardHeading,
                      ),
                      Text(
                        '${report.transactionCount} transaksi tercatat',
                        style: AppTypography.micro,
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(LucideIcons.chevronRight, size: 18),
                    onPressed: () => _shiftMonth(1),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            // Net Profit Hero Card
            SurfaceCard(
              borderColor: context.accentBorder,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Laba Bersih Bulan Ini',
                        style: AppTypography.label,
                      ),
                      MicroBadge(
                        label: growthLabel,
                        tone:
                            growth == null
                                ? MicroBadgeTone.neutral
                                : growth >= 0
                                ? MicroBadgeTone.lime
                                : MicroBadgeTone.danger,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    CurrencyFormatter.rupiah(
                      report.netProfitAfterInvestorPayouts,
                      showPlus: true,
                    ),
                    style: AppTypography.display.copyWith(
                      color:
                          report.netProfitAfterInvestorPayouts >= 0
                              ? context.accentText
                              : AppColors.dangerText,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _MiniMetric(
                          label: 'Total Omzet',
                          value: CurrencyFormatter.rupiah(report.totalRevenue),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _MiniMetric(
                          label: 'Total Modal',
                          value: CurrencyFormatter.rupiah(report.totalCost),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            // Breakdown Card
            SurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Rincian Pemasukan & Beban',
                    style: AppTypography.cardHeading,
                  ),
                  const SizedBox(height: 10),
                  _ReportRow(
                    label: 'Omzet Penjualan Robux',
                    value: CurrencyFormatter.rupiah(report.robuxRevenue),
                  ),
                  _ReportRow(
                    label: 'Modal FIFO Robux',
                    value: '-${CurrencyFormatter.rupiah(report.robuxCost)}',
                  ),
                  _ReportRow(
                    label: 'Laba Robux',
                    value: CurrencyFormatter.rupiah(
                      report.robuxProfit,
                      showPlus: true,
                    ),
                    valueColor:
                        report.robuxProfit >= 0
                            ? context.accentText
                            : AppColors.dangerText,
                  ),
                  const Divider(height: 16),
                  _ReportRow(
                    label: 'Omzet App Premium',
                    value: CurrencyFormatter.rupiah(report.premiumRevenue),
                  ),
                  _ReportRow(
                    label: 'Modal Supplier App',
                    value: '-${CurrencyFormatter.rupiah(report.premiumCost)}',
                  ),
                  _ReportRow(
                    label: 'Laba App Premium',
                    value: CurrencyFormatter.rupiah(
                      report.premiumProfit,
                      showPlus: true,
                    ),
                    valueColor:
                        report.premiumProfit >= 0
                            ? context.accentText
                            : AppColors.dangerText,
                  ),
                  const Divider(height: 16),
                  _ReportRow(
                    label: 'Bagi Hasil Investor Dibayar',
                    value:
                        '-${CurrencyFormatter.rupiah(report.investorPayoutsMonth)}',
                    valueColor:
                        report.investorPayoutsMonth > 0
                            ? AppColors.warningText
                            : null,
                  ),
                  _ReportRow(
                    label: 'Penggunaan Pribadi',
                    value: CurrencyFormatter.robux(report.personalUsageRobux),
                  ),
                  _ReportRow(
                    label: 'Piutang Belum Lunas (Bln Ini)',
                    value: CurrencyFormatter.rupiah(
                      report.unpaidReceivablesMonth,
                    ),
                    valueColor:
                        report.unpaidReceivablesMonth > 0
                            ? AppColors.warningText
                            : null,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            // Obligations Snapshot
            SurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Posisi Kewajiban Aktif Saat Ini',
                    style: AppTypography.cardHeading,
                  ),
                  const SizedBox(height: 10),
                  _ReportRow(
                    label: 'Pinjaman Batch Belum Lunas',
                    value: CurrencyFormatter.rupiah(
                      report.activeLoanObligation,
                    ),
                    valueColor:
                        report.activeLoanObligation > 0
                            ? AppColors.warningText
                            : null,
                  ),
                  _ReportRow(
                    label: 'Modal Investor Aktif',
                    value: CurrencyFormatter.rupiah(
                      report.activeInvestorCapital,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            PrimaryLimeButton(
              label: 'Bagikan Ringkasan Laporan',
              icon: LucideIcons.share2,
              onPressed: () => _shareSummaryText(report),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 44,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  backgroundColor: context.accentBg,
                  foregroundColor: context.accentText,
                  side: BorderSide(color: context.accentBorder),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: Icon(
                  LucideIcons.fileSpreadsheet,
                  size: 16,
                  color: context.accentText,
                ),
                label: Text(
                  'Ekspor CSV Bulan Ini',
                  style: AppTypography.label.copyWith(
                    color: context.accentText,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                onPressed: () => _exportMonthCsv(allSales),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniMetric extends StatelessWidget {
  const _MiniMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: context.surfaceInput,
        borderRadius: BorderRadius.circular(11),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTypography.micro),
          const SizedBox(height: 2),
          Text(
            value,
            style: AppTypography.bodyMedium.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _ReportRow extends StatelessWidget {
  const _ReportRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 7),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: context.surfaceInput,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text(label, style: AppTypography.label)),
          const SizedBox(width: 8),
          Text(
            value,
            style: AppTypography.label.copyWith(
              color: valueColor ?? context.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

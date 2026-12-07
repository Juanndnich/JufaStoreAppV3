import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/theme/app_theme_ext.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/dark_alert_dialog.dart';
import '../../../../core/widgets/primary_lime_button.dart';
import '../../../../core/widgets/surface_card.dart';
import '../../data/investor_repository.dart';

class AddInvestorScreen extends ConsumerStatefulWidget {
  const AddInvestorScreen({super.key});

  @override
  ConsumerState<AddInvestorScreen> createState() => _AddInvestorScreenState();
}

class _AddInvestorScreenState extends ConsumerState<AddInvestorScreen> {
  final _nameCtrl = TextEditingController();
  final _capitalCtrl = TextEditingController();
  final _shareCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  DateTime _joinDate = DateTime.now();
  DateTime? _targetDate;
  bool _saving = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _capitalCtrl.dispose();
    _shareCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate({
    required DateTime initial,
    required ValueChanged<DateTime> onSelected,
  }) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null && mounted) setState(() => onSelected(picked));
  }

  double _extractSharePercent(String raw) {
    final pctMatch = RegExp(r'(\d+(?:[.,]\d+)?)\s*%').firstMatch(raw);
    if (pctMatch != null) {
      return CurrencyFormatter.parseDouble(pctMatch.group(1) ?? '');
    }
    final firstNum = RegExp(r'\d+(?:[.,]\d+)?').firstMatch(raw);
    if (firstNum != null) {
      final parsed = CurrencyFormatter.parseDouble(firstNum.group(0) ?? '');
      if (parsed > 0 && parsed <= 100) return parsed;
    }
    return 0;
  }

  Future<void> _save() async {
    final name = _nameCtrl.text.trim();
    final capital = CurrencyFormatter.parseInt(_capitalCtrl.text);
    final shareRaw = _shareCtrl.text.trim();
    if (name.isEmpty || capital <= 0 || shareRaw.isEmpty) {
      await DarkAlertDialog.showMessage(
        context,
        title: 'Data Belum Lengkap',
        message: 'Isi Nama Investor, Nominal Modal, dan Skema Bagi Hasil.',
        tone: AlertTone.warning,
      );
      return;
    }

    if (_targetDate != null) {
      final joinDay = DateTime(_joinDate.year, _joinDate.month, _joinDate.day);
      final targetDay = DateTime(
        _targetDate!.year,
        _targetDate!.month,
        _targetDate!.day,
      );
      if (targetDay.isBefore(joinDay)) {
        await DarkAlertDialog.showMessage(
          context,
          title: 'Target Pengembalian Tidak Valid',
          message:
              'Tanggal target pengembalian tidak boleh lebih awal dari tanggal masuk modal.',
          tone: AlertTone.warning,
        );
        return;
      }
    }

    final pct = _extractSharePercent(shareRaw);
    setState(() => _saving = true);
    try {
      await ref
          .read(investorRepositoryProvider)
          .addInvestor(
            name: name,
            capitalAmount: capital,
            profitShareScheme: shareRaw,
            profitSharePercent: pct > 0 && pct <= 100 ? pct : 0,
            joinDate: _joinDate,
            targetReturnDate: _targetDate,
            notes: _notesCtrl.text,
          );
      if (!mounted) return;
      await DarkAlertDialog.showMessage(
        context,
        title: 'Investor Tersimpan!',
        message:
            '$name (${CurrencyFormatter.rupiah(capital)}) berhasil ditambahkan ke daftar investor.',
        tone: AlertTone.success,
      );
      if (mounted) context.pop();
    } catch (e) {
      if (!mounted) return;
      await DarkAlertDialog.showMessage(
        context,
        title: 'Gagal Menyimpan Investor',
        message: 'Terjadi kesalahan saat menyimpan data: $e',
        tone: AlertTone.danger,
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft, size: 20),
          onPressed: () => context.pop(),
        ),
        title: const Text('Tambah Investor Baru'),
      ),
      body: SafeArea(
        child: ListView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            SurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Nama Investor / Pemodal *',
                    style: AppTypography.label,
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _nameCtrl,
                    style: AppTypography.bodyMedium,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      hintText: 'Contoh: Budi Santoso',
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Nominal Modal Masuk (Rp) *',
                    style: AppTypography.label,
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _capitalCtrl,
                    keyboardType: TextInputType.number,
                    style: AppTypography.bodyMedium,
                    decoration: const InputDecoration(
                      hintText: 'Contoh: 1500000',
                      prefixText: 'Rp ',
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Skema Bagi Hasil (% atau Nominal) *',
                    style: AppTypography.label,
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _shareCtrl,
                    style: AppTypography.bodyMedium,
                    decoration: const InputDecoration(
                      hintText: 'Contoh: Bagi Hasil 15%',
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Tanggal Masuk Modal *',
                    style: AppTypography.label,
                  ),
                  const SizedBox(height: 6),
                  _DateTile(
                    value: DateFormatter.shortDate(_joinDate),
                    onTap:
                        () => _pickDate(
                          initial: _joinDate,
                          onSelected: (d) => _joinDate = d,
                        ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Target Pengembalian (Opsional)',
                    style: AppTypography.label,
                  ),
                  const SizedBox(height: 6),
                  _DateTile(
                    value:
                        _targetDate == null
                            ? 'Belum diatur'
                            : DateFormatter.shortDate(_targetDate!),
                    onTap:
                        () => _pickDate(
                          initial:
                              _targetDate ??
                              DateTime.now().add(const Duration(days: 30)),
                          onSelected: (d) => _targetDate = d,
                        ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Catatan / Kontak WA (Opsional)',
                    style: AppTypography.label,
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _notesCtrl,
                    style: AppTypography.bodyMedium,
                    decoration: const InputDecoration(
                      hintText: 'Contoh: WA 0812xxx — modal putaran Des',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            PrimaryLimeButton(
              label: 'Simpan Data Investor',
              isLoading: _saving,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}

class _DateTile extends StatelessWidget {
  const _DateTile({required this.value, required this.onTap});

  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: context.surfaceInput,
          borderRadius: BorderRadius.circular(11),
          border: Border.all(color: context.subtleBorder),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(value, style: AppTypography.bodyMedium),
            Icon(LucideIcons.calendar, size: 16, color: context.accentText),
          ],
        ),
      ),
    );
  }
}

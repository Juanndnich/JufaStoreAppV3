import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme_ext.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/dark_alert_dialog.dart';
import '../../../../core/widgets/primary_lime_button.dart';
import '../../../../core/widgets/surface_card.dart';
import '../../data/stock_repository.dart';

class PersonalUsageFormCard extends ConsumerStatefulWidget {
  const PersonalUsageFormCard({super.key});

  @override
  ConsumerState<PersonalUsageFormCard> createState() =>
      _PersonalUsageFormCardState();
}

class _PersonalUsageFormCardState extends ConsumerState<PersonalUsageFormCard> {
  final _amountCtrl = TextEditingController();
  final _purposeCtrl = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _amountCtrl.dispose();
    _purposeCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final robux = CurrencyFormatter.parseInt(_amountCtrl.text);
    final purpose = _purposeCtrl.text.trim();
    if (robux <= 0 || purpose.isEmpty) {
      await DarkAlertDialog.showMessage(
        context,
        title: 'Data Belum Lengkap',
        message: 'Isi nominal Robux dan tujuan penggunaan pribadi.',
        tone: AlertTone.warning,
      );
      return;
    }

    setState(() => _saving = true);
    try {
      await ref
          .read(stockRepositoryProvider)
          .recordPersonalUsage(
            robuxAmount: robux,
            purpose: purpose,
            usageDate: DateTime.now(),
          );
      if (!mounted) return;
      _amountCtrl.clear();
      _purposeCtrl.clear();
      await DarkAlertDialog.showMessage(
        context,
        title: 'Penggunaan Tercatat',
        message:
            '${CurrencyFormatter.robux(robux)} dipotong dari stock aktif & masuk riwayat penggunaan pribadi.',
        tone: AlertTone.success,
      );
    } catch (e) {
      if (!mounted) return;
      await DarkAlertDialog.showMessage(
        context,
        title: 'Gagal Memotong Stock',
        message: e.toString().replaceFirst('Bad state: ', ''),
        tone: AlertTone.danger,
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      borderColor: context.accentBorder,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Catat Penggunaan Pribadi',
            style: AppTypography.cardHeading,
          ),
          const SizedBox(height: 12),
          const Text('Nominal Robux *', style: AppTypography.label),
          const SizedBox(height: 6),
          TextField(
            controller: _amountCtrl,
            keyboardType: TextInputType.number,
            style: AppTypography.bodyMedium,
            decoration: const InputDecoration(hintText: 'Contoh: 500'),
          ),
          const SizedBox(height: 12),
          const Text('Tujuan Penggunaan *', style: AppTypography.label),
          const SizedBox(height: 6),
          TextField(
            controller: _purposeCtrl,
            style: AppTypography.bodyMedium,
            decoration: const InputDecoration(
              hintText: 'Contoh: Beli Item Avatar / Giveaway',
            ),
          ),
          const SizedBox(height: 14),
          PrimaryLimeButton(
            label: 'Simpan & Potong Stock',
            height: 44,
            isLoading: _saving,
            onPressed: _save,
          ),
        ],
      ),
    );
  }
}

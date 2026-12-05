import 'package:material_ui/material_ui.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../data/auth_repository.dart';
import '../controllers/onboarding_controller.dart';
import '../widgets/pin_keypad_widget.dart';

class PinLockScreen extends ConsumerStatefulWidget {
  const PinLockScreen({super.key});

  @override
  ConsumerState<PinLockScreen> createState() => _PinLockScreenState();
}

class _PinLockScreenState extends ConsumerState<PinLockScreen> {
  String _pin = '';
  bool _hasError = false;

  Future<void> _onDigit(String digit) async {
    if (_pin.length >= 6) return;
    setState(() {
      _hasError = false;
      _pin += digit;
    });

    if (_pin.length == 6) {
      final ok = await ref.read(authRepositoryProvider).verifyPin(_pin);
      if (!mounted) return;
      if (ok) {
        ref.read(sessionLockedProvider.notifier).unlock();
        context.go(AppRoutes.home);
      } else {
        setState(() {
          _hasError = true;
          _pin = '';
        });
      }
    }
  }

  void _onBackspace() {
    if (_pin.isEmpty) return;
    setState(() {
      _hasError = false;
      _pin = _pin.substring(0, _pin.length - 1);
    });
  }

  void _onClearAll() {
    setState(() {
      _hasError = false;
      _pin = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    final name = ref.watch(profileNameProvider);

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: AppColors.bgPrimary,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: Column(
              children: [
                const Spacer(),
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.limeBorder, width: 1.2),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Image.asset(
                    'assets/icons/jufa_store_icon.png',
                    fit: BoxFit.cover,
                  ),
                ).animate().fadeIn().scale(begin: const Offset(0.92, 0.92)),
                const SizedBox(height: 16),
                Text(
                  name.isEmpty ? 'Jufa Store' : 'Halo, $name',
                  style: AppTypography.pageTitle,
                ),
                const SizedBox(height: 4),
                Text(
                  _hasError
                      ? 'PIN salah, silakan coba lagi'
                      : 'Masukkan PIN 6 digit untuk membuka aplikasi',
                  style: AppTypography.label.copyWith(
                    color:
                        _hasError
                            ? AppColors.dangerText
                            : AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 22),
                PinDotsRow(length: _pin.length, hasError: _hasError),
                const Spacer(),
                PinKeypadWidget(
                  onDigit: _onDigit,
                  onBackspace: _onBackspace,
                  onClearAll: _onClearAll,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

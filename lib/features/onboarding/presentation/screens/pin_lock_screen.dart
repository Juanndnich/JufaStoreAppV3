import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_ext.dart';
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
  bool _verifying = false;
  int _failedAttempts = 0;
  int _lockoutSeconds = 0;
  Timer? _cooldownTimer;

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    super.dispose();
  }

  void _startCooldown(int seconds) {
    _cooldownTimer?.cancel();
    setState(() => _lockoutSeconds = seconds);
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_lockoutSeconds <= 1) {
        timer.cancel();
        setState(() {
          _lockoutSeconds = 0;
          _failedAttempts = 0;
        });
      } else {
        setState(() => _lockoutSeconds--);
      }
    });
  }

  Future<void> _onDigit(String digit) async {
    if (_verifying || _lockoutSeconds > 0 || _pin.length >= 6) return;
    setState(() {
      _hasError = false;
      _pin += digit;
    });

    if (_pin.length == 6) {
      _verifying = true;
      try {
        final ok = await ref.read(authRepositoryProvider).verifyPin(_pin);
        if (!mounted) return;
        if (ok) {
          _failedAttempts = 0;
          ref.read(sessionLockedProvider.notifier).unlock();
          final pending = ref.read(pendingRouteAfterUnlockProvider);
          ref.read(pendingRouteAfterUnlockProvider.notifier).state = null;
          context.go(AppRoutes.home);
          if (pending != null && pending.startsWith('/')) {
            Future.microtask(() {
              if (mounted) context.push(pending);
            });
          }
        } else {
          _failedAttempts++;
          setState(() {
            _hasError = true;
            _pin = '';
          });
          if (_failedAttempts >= 5) {
            _startCooldown(15);
          }
        }
      } finally {
        _verifying = false;
      }
    }
  }

  void _onBackspace() {
    if (_verifying || _lockoutSeconds > 0 || _pin.isEmpty) return;
    setState(() {
      _hasError = false;
      _pin = _pin.substring(0, _pin.length - 1);
    });
  }

  void _onClearAll() {
    if (_verifying || _lockoutSeconds > 0) return;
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
        backgroundColor: Colors.transparent,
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
                    border: Border.all(color: context.accentBorder, width: 1.2),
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
                  _lockoutSeconds > 0
                      ? 'Terlalu banyak percobaan salah. Coba lagi dalam $_lockoutSeconds detik.'
                      : _hasError
                      ? 'PIN salah, silakan coba lagi'
                      : 'Masukkan PIN 6 digit untuk membuka aplikasi',
                  textAlign: TextAlign.center,
                  style: AppTypography.label.copyWith(
                    color:
                        (_hasError || _lockoutSeconds > 0)
                            ? AppColors.dangerText
                            : AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 22),
                PinDotsRow(
                  length: _pin.length,
                  hasError: _hasError || _lockoutSeconds > 0,
                ),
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

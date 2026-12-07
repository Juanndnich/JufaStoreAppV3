import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_ext.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/dark_alert_dialog.dart';
import '../../../../core/widgets/primary_lime_button.dart';
import '../../data/auth_repository.dart';
import '../controllers/onboarding_controller.dart';
import '../widgets/pin_keypad_widget.dart';

class SetupProfilePinScreen extends ConsumerStatefulWidget {
  const SetupProfilePinScreen({super.key, this.isChangePinMode = false});

  final bool isChangePinMode;

  @override
  ConsumerState<SetupProfilePinScreen> createState() =>
      _SetupProfilePinScreenState();
}

class _SetupProfilePinScreenState extends ConsumerState<SetupProfilePinScreen> {
  final _nameCtrl = TextEditingController();
  String _oldPin = '';
  bool _oldPinVerified = false;
  bool _verifyingOldPin = false;
  String _pin = '';
  String _confirmPin = '';
  bool _isConfirmStep = false;
  bool _hasError = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    if (widget.isChangePinMode) {
      _nameCtrl.text = ref.read(authRepositoryProvider).profileName;
    } else {
      _oldPinVerified = true;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _onDigit(String digit) async {
    if (_verifyingOldPin || _saving) return;

    if (widget.isChangePinMode && !_oldPinVerified) {
      if (_oldPin.length >= 6) return;
      setState(() {
        _hasError = false;
        _oldPin += digit;
      });
      if (_oldPin.length == 6) {
        _verifyingOldPin = true;
        try {
          final ok = await ref.read(authRepositoryProvider).verifyPin(_oldPin);
          if (!mounted) return;
          if (ok) {
            setState(() {
              _oldPinVerified = true;
              _hasError = false;
            });
          } else {
            setState(() {
              _hasError = true;
              _oldPin = '';
            });
          }
        } finally {
          _verifyingOldPin = false;
        }
      }
      return;
    }

    setState(() {
      _hasError = false;
      if (!_isConfirmStep) {
        if (_pin.length < 6) _pin += digit;
        if (_pin.length == 6) _isConfirmStep = true;
      } else {
        if (_confirmPin.length < 6) _confirmPin += digit;
      }
    });
  }

  void _onBackspace() {
    if (_verifyingOldPin || _saving) return;
    setState(() {
      _hasError = false;
      if (widget.isChangePinMode && !_oldPinVerified) {
        if (_oldPin.isNotEmpty) {
          _oldPin = _oldPin.substring(0, _oldPin.length - 1);
        }
        return;
      }
      if (_isConfirmStep) {
        if (_confirmPin.isNotEmpty) {
          _confirmPin = _confirmPin.substring(0, _confirmPin.length - 1);
        } else {
          _isConfirmStep = false;
        }
      } else if (_pin.isNotEmpty) {
        _pin = _pin.substring(0, _pin.length - 1);
      }
    });
  }

  void _onClearAll() {
    if (_verifyingOldPin || _saving) return;
    setState(() {
      _hasError = false;
      if (widget.isChangePinMode && !_oldPinVerified) {
        _oldPin = '';
        return;
      }
      if (_isConfirmStep) {
        _confirmPin = '';
      } else {
        _pin = '';
      }
    });
  }

  Future<void> _submit() async {
    final name = _nameCtrl.text.trim();
    if (!widget.isChangePinMode && name.isEmpty) {
      await DarkAlertDialog.showMessage(
        context,
        title: 'Nama Profil Kosong',
        message: 'Masukkan nama profil atau nama kasir terlebih dahulu.',
        tone: AlertTone.warning,
      );
      return;
    }
    if (_pin.length < 6 || _confirmPin.length < 6) {
      await DarkAlertDialog.showMessage(
        context,
        title: 'PIN Belum Lengkap',
        message: 'Masukkan dan konfirmasi PIN keamanan 6 digit.',
        tone: AlertTone.warning,
      );
      return;
    }
    if (_pin != _confirmPin) {
      setState(() {
        _hasError = true;
        _confirmPin = '';
      });
      await DarkAlertDialog.showMessage(
        context,
        title: 'PIN Tidak Cocok',
        message: 'Konfirmasi PIN harus sama dengan PIN pertama.',
        tone: AlertTone.danger,
      );
      return;
    }

    setState(() => _saving = true);
    try {
      final auth = ref.read(authRepositoryProvider);
      if (widget.isChangePinMode) {
        await auth.updatePin(_pin);
        if (!mounted) return;
        setState(() => _saving = false);
        await DarkAlertDialog.showMessage(
          context,
          title: 'PIN Diperbarui',
          message: 'PIN keamanan 6 digit berhasil diperbarui.',
          tone: AlertTone.success,
        );
        if (mounted) context.pop();
      } else {
        await auth.completeOnboarding(profileName: name, pin: _pin);
        ref.read(profileNameProvider.notifier).state = name;
        ref.read(sessionLockedProvider.notifier).unlock();
        if (!mounted) return;
        context.go(AppRoutes.home);
      }
    } catch (e) {
      if (!mounted) return;
      await DarkAlertDialog.showMessage(
        context,
        title: 'Gagal Menyimpan PIN',
        message: 'Terjadi kesalahan saat menyimpan PIN: $e',
        tone: AlertTone.danger,
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final awaitingOld = widget.isChangePinMode && !_oldPinVerified;
    final activeLen =
        awaitingOld
            ? _oldPin.length
            : _isConfirmStep
            ? _confirmPin.length
            : _pin.length;
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft, size: 20),
          onPressed: () => context.pop(),
        ),
        title: Text(
          widget.isChangePinMode ? 'Ubah PIN Keamanan' : 'Buat Profil & PIN',
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!widget.isChangePinMode) ...[
                Text('Nama Profil / Kasir *', style: AppTypography.label),
                const SizedBox(height: 6),
                TextField(
                  controller: _nameCtrl,
                  style: AppTypography.bodyMedium,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(
                    hintText: 'Contoh: Jufa Admin',
                    prefixIcon: Icon(
                      LucideIcons.user,
                      size: 18,
                      color: context.accentText,
                    ),
                  ),
                ),
                const SizedBox(height: 22),
              ],
              Center(
                child: Text(
                  awaitingOld
                      ? 'Verifikasi PIN Saat Ini'
                      : _isConfirmStep
                      ? 'Konfirmasi PIN 6 Digit'
                      : widget.isChangePinMode
                      ? 'Buat PIN Baru 6 Digit'
                      : 'Buat PIN Keamanan 6 Digit',
                  style: AppTypography.cardHeading,
                ),
              ),
              const SizedBox(height: 6),
              Center(
                child: Text(
                  awaitingOld
                      ? (_hasError
                          ? 'PIN saat ini salah, silakan coba lagi'
                          : 'Masukkan PIN lama 6 digit sebelum mengganti PIN')
                      : _isConfirmStep
                      ? 'Masukkan ulang PIN yang sama untuk memastikan'
                      : 'Digunakan untuk mengunci akses aplikasi Jufa Store',
                  textAlign: TextAlign.center,
                  style: AppTypography.micro.copyWith(
                    color:
                        (awaitingOld && _hasError)
                            ? AppColors.dangerText
                            : AppColors.textMuted,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              PinDotsRow(length: activeLen, hasError: _hasError),
              const SizedBox(height: 24),
              PinKeypadWidget(
                onDigit: _onDigit,
                onBackspace: _onBackspace,
                onClearAll: _onClearAll,
              ),
              const SizedBox(height: 10),
              if (!awaitingOld)
                PrimaryLimeButton(
                  label:
                      widget.isChangePinMode
                          ? 'Simpan PIN Baru'
                          : 'Simpan & Masuk Dashboard',
                  isLoading: _saving,
                  onPressed:
                      _pin.length == 6 && _confirmPin.length == 6
                          ? _submit
                          : null,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'dart:math' as math;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/services/local_notification_service.dart';
import '../../../../core/theme/app_theme_ext.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../app_update/data/native_update_bridge.dart';
import '../../data/auth_repository.dart';
import '../controllers/onboarding_controller.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _haloScale;
  late final Animation<double> _logoScale;
  late final Animation<double> _logoFade;
  late final Animation<double> _textFade;
  late final Animation<Offset> _textSlide;
  late final Animation<double> _progress;
  late final Animation<double> _exitFade;

  String _versionLabel = 'v1.3.0';

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1350),
    );

    _haloScale = Tween<double>(begin: 0.7, end: 1.08).animate(
      CurvedAnimation(
        parent: _ctrl,
        curve: const Interval(0.0, 0.72, curve: Curves.easeOutCubic),
      ),
    );
    _logoScale = Tween<double>(begin: 0.78, end: 1.0).animate(
      CurvedAnimation(
        parent: _ctrl,
        curve: const Interval(0.05, 0.48, curve: Curves.easeOutBack),
      ),
    );
    _logoFade = CurvedAnimation(
      parent: _ctrl,
      curve: const Interval(0.0, 0.35, curve: Curves.easeOut),
    );
    _textFade = CurvedAnimation(
      parent: _ctrl,
      curve: const Interval(0.22, 0.58, curve: Curves.easeOut),
    );
    _textSlide = Tween<Offset>(
      begin: const Offset(0, 0.22),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _ctrl,
        curve: const Interval(0.22, 0.58, curve: Curves.easeOutCubic),
      ),
    );
    _progress = CurvedAnimation(
      parent: _ctrl,
      curve: const Interval(0.18, 0.82, curve: Curves.easeInOutCubic),
    );
    _exitFade = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _ctrl,
        curve: const Interval(0.84, 1.0, curve: Curves.easeInCubic),
      ),
    );

    _loadVersion();
    _runAndNavigate();
  }

  Future<void> _loadVersion() async {
    try {
      final info = await PackageInfo.fromPlatform();
      if (mounted && info.version.isNotEmpty) {
        setState(() => _versionLabel = 'v${info.version}');
      }
    } catch (_) {}
  }

  Future<void> _runAndNavigate() async {
    await _ctrl.forward();
    if (!mounted) return;

    final auth = ref.read(authRepositoryProvider);
    if (!auth.isOnboardingDone) {
      context.go(AppRoutes.welcome);
      return;
    }

    final launchPayload =
        LocalNotificationService.instance.consumePendingLaunchPayload() ??
        await NativeUpdateBridge.consumeInitialRoute();
    if (!mounted) return;
    if (launchPayload != null && launchPayload.startsWith('/')) {
      ref.read(pendingRouteAfterUnlockProvider.notifier).state = launchPayload;
    }

    if (auth.isPinLockEnabled) {
      ref.read(sessionLockedProvider.notifier).lock();
      context.go(AppRoutes.pinLock);
    } else {
      ref.read(sessionLockedProvider.notifier).unlock();
      context.go(AppRoutes.home);
      final pending = ref.read(pendingRouteAfterUnlockProvider);
      if (pending != null) {
        ref.read(pendingRouteAfterUnlockProvider.notifier).state = null;
        Future.microtask(() {
          if (mounted) context.push(pending);
        });
      }
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bg = Theme.of(context).scaffoldBackgroundColor;
    final accent = context.accent;
    final accent2 = context.isGradientTheme ? context.accent2 : accent;

    return Scaffold(
      backgroundColor: bg,
      body: AnimatedBuilder(
        animation: _ctrl,
        builder: (context, _) {
          return Opacity(
            opacity: _exitFade.value,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Ambient radial glow behind emblem
                Transform.scale(
                  scale: _haloScale.value,
                  child: Container(
                    width: 260,
                    height: 260,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          accent.withValues(alpha: 0.22),
                          accent2.withValues(alpha: 0.06),
                          accent.withValues(alpha: 0.0),
                        ],
                      ),
                    ),
                  ),
                ),
                // Subtle rotating orbital arc ring
                Transform.rotate(
                  angle: _ctrl.value * math.pi * 0.85,
                  child: Opacity(
                    opacity: _logoFade.value * 0.55,
                    child: Container(
                      width: 150,
                      height: 150,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: context.accentBorder,
                          width: 1.2,
                        ),
                      ),
                    ),
                  ),
                ),
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Outer halo frame + mascot icon
                      FadeTransition(
                        opacity: _logoFade,
                        child: Transform.scale(
                          scale: _logoScale.value,
                          child: Container(
                            width: 126,
                            height: 126,
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: context.accentBg,
                              borderRadius: BorderRadius.circular(34),
                              border: Border.all(
                                color: context.accentBorder,
                                width: 1.4,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: accent.withValues(alpha: 0.24),
                                  blurRadius: 34,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(
                                  color: accent.withValues(alpha: 0.65),
                                  width: 1.6,
                                ),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: Image.asset(
                                'assets/icons/jufa_store_icon.png',
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Wordmark & tagline
                      FadeTransition(
                        opacity: _textFade,
                        child: SlideTransition(
                          position: _textSlide,
                          child: Column(
                            children: [
                              RichText(
                                text: TextSpan(
                                  style: AppTypography.display.copyWith(
                                    fontSize: 30,
                                  ),
                                  children: [
                                    TextSpan(
                                      text: 'Jufa ',
                                      style: TextStyle(
                                        color: context.textPrimary,
                                      ),
                                    ),
                                    TextSpan(
                                      text: 'Store',
                                      style: TextStyle(
                                        color: context.accentText,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'POS Robux & Reseller App Premium',
                                style: AppTypography.label.copyWith(
                                  color: context.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 22),
                              // Smooth progress bar
                              Container(
                                width: 144,
                                height: 5,
                                decoration: BoxDecoration(
                                  color: context.surfaceCard,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                clipBehavior: Clip.antiAlias,
                                alignment: Alignment.centerLeft,
                                child: FractionallySizedBox(
                                  widthFactor: _progress.value.clamp(0.0, 1.0),
                                  child: Container(
                                    decoration: context.accentFillDecoration(
                                      borderRadius: 999,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              // Version pill
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: context.accentBg,
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: context.accentBorder,
                                  ),
                                ),
                                child: Text(
                                  _versionLabel,
                                  style: AppTypography.micro.copyWith(
                                    color: context.accentText,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

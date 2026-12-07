import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/services/local_notification_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_typography.dart';
import '../../data/auth_repository.dart';
import '../controllers/onboarding_controller.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  bool _exiting = false;

  @override
  void initState() {
    super.initState();
    _navigateAfterSplash();
  }

  Future<void> _navigateAfterSplash() async {
    await Future<void>.delayed(const Duration(milliseconds: 1450));
    if (!mounted) return;

    setState(() => _exiting = true);
    await Future<void>.delayed(const Duration(milliseconds: 280));
    if (!mounted) return;

    final auth = ref.read(authRepositoryProvider);
    if (!auth.isOnboardingDone) {
      context.go(AppRoutes.welcome);
      return;
    }

    final launchPayload =
        LocalNotificationService.instance.consumePendingLaunchPayload();
    if (launchPayload == AppRoutes.appUpdate) {
      ref.read(pendingRouteAfterUnlockProvider.notifier).state =
          AppRoutes.appUpdate;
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
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: AnimatedOpacity(
        opacity: _exiting ? 0.0 : 1.0,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeInCubic,
        child: AnimatedScale(
          scale: _exiting ? 1.06 : 1.0,
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeInCubic,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Subtle pulsing ambient glow behind mascot
              Container(
                    width: 240,
                    height: 240,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          AppColors.accentGlow.withValues(alpha: 0.22),
                          AppColors.accentGlow.withValues(alpha: 0.0),
                        ],
                      ),
                    ),
                  )
                  .animate()
                  .fadeIn(duration: const Duration(milliseconds: 700))
                  .scale(
                    begin: const Offset(0.65, 0.65),
                    end: const Offset(1.12, 1.12),
                    duration: const Duration(milliseconds: 1200),
                    curve: AppMotion.smoothCurve,
                  ),
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                          width: 116,
                          height: 116,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(30),
                            border: Border.all(
                              color: AppColors.limeBorder,
                              width: 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.accentGlow.withValues(
                                  alpha: 0.28,
                                ),
                                blurRadius: 40,
                                spreadRadius: 4,
                              ),
                            ],
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Image.asset(
                            'assets/icons/jufa_store_icon.png',
                            fit: BoxFit.cover,
                          ),
                        )
                        .animate()
                        .fadeIn(
                          duration: const Duration(milliseconds: 620),
                          curve: AppMotion.smoothCurve,
                        )
                        .scale(
                          begin: const Offset(0.72, 0.72),
                          end: const Offset(1.0, 1.0),
                          duration: const Duration(milliseconds: 720),
                          curve: AppMotion.bounceCurve,
                        )
                        .shimmer(
                          delay: const Duration(milliseconds: 500),
                          duration: const Duration(milliseconds: 750),
                          color: AppColors.accentLime.withValues(alpha: 0.25),
                        ),
                    const SizedBox(height: 22),
                    RichText(
                          text: TextSpan(
                            style: AppTypography.display.copyWith(fontSize: 30),
                            children: const [
                              TextSpan(
                                text: 'Jufa ',
                                style: TextStyle(color: AppColors.textPrimary),
                              ),
                              TextSpan(
                                text: 'Store',
                                style: TextStyle(color: AppColors.accentLime),
                              ),
                            ],
                          ),
                        )
                        .animate(delay: const Duration(milliseconds: 220))
                        .fadeIn(duration: const Duration(milliseconds: 480))
                        .slideY(
                          begin: 0.25,
                          end: 0,
                          curve: AppMotion.smoothCurve,
                        ),
                    const SizedBox(height: 6),
                    Text(
                          'POS Robux & Aplikasi Premium',
                          style: AppTypography.label.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        )
                        .animate(delay: const Duration(milliseconds: 360))
                        .fadeIn(duration: const Duration(milliseconds: 450))
                        .slideY(
                          begin: 0.2,
                          end: 0,
                          curve: AppMotion.smoothCurve,
                        ),
                    const SizedBox(height: 26),
                    // Smooth animated progress pill
                    Container(
                          width: 120,
                          height: 4,
                          decoration: BoxDecoration(
                            color: AppColors.bgCard,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          clipBehavior: Clip.antiAlias,
                          alignment: Alignment.centerLeft,
                          child: TweenAnimationBuilder<double>(
                            tween: Tween<double>(begin: 0.0, end: 1.0),
                            duration: const Duration(milliseconds: 1150),
                            curve: AppMotion.smoothCurve,
                            builder: (context, value, _) {
                              return FractionallySizedBox(
                                widthFactor: value,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: AppColors.accentLime,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                ),
                              );
                            },
                          ),
                        )
                        .animate(delay: const Duration(milliseconds: 280))
                        .fadeIn(duration: const Duration(milliseconds: 350)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

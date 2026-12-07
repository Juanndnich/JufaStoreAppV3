import 'package:material_ui/material_ui.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/primary_lime_button.dart';

class WelcomeLandingScreen extends StatelessWidget {
  const WelcomeLandingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          // Subtle top ambient lime glow matching POS 1
          Positioned(
            top: -120,
            left: -60,
            right: -60,
            child: Container(
              height: 380,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.accentGlow.withValues(alpha: 0.14),
                    AppColors.bgPrimary.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
              child: Column(
                children: [
                  const Spacer(flex: 3),
                  Container(
                        width: 108,
                        height: 108,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(
                            color: AppColors.limeBorder,
                            width: 1.4,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.accentGlow.withValues(
                                alpha: 0.22,
                              ),
                              blurRadius: 32,
                              spreadRadius: 2,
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
                      .fadeIn(duration: AppMotion.cardEntrance)
                      .scale(
                        begin: const Offset(0.9, 0.9),
                        end: const Offset(1, 1),
                        curve: AppMotion.defaultCurve,
                      ),
                  const SizedBox(height: 24),
                  RichText(
                        text: TextSpan(
                          style: AppTypography.display.copyWith(fontSize: 32),
                          children: [
                            TextSpan(
                              text: 'Jufa ',
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                            ),
                            const TextSpan(
                              text: 'Store',
                              style: TextStyle(color: AppColors.accentLime),
                            ),
                          ],
                        ),
                      )
                      .animate(delay: const Duration(milliseconds: 90))
                      .fadeIn()
                      .slideY(begin: 0.15, end: 0),
                  const SizedBox(height: 12),
                  Text(
                        'Kasir pintar untuk pantau stock Robux, hitung rate otomatis, dan catat setiap penjualan dengan cepat.',
                        textAlign: TextAlign.center,
                        style: AppTypography.label.copyWith(
                          fontSize: 13,
                          height: 1.55,
                        ),
                      )
                      .animate(delay: const Duration(milliseconds: 160))
                      .fadeIn()
                      .slideY(begin: 0.15, end: 0),
                  const Spacer(flex: 4),
                  PrimaryLimeButton(
                        label: 'Mulai Sekarang',
                        icon: LucideIcons.arrowRight,
                        height: 52,
                        onPressed:
                            () => context.push(AppRoutes.setupProfilePin),
                      )
                      .animate(delay: const Duration(milliseconds: 240))
                      .fadeIn()
                      .slideY(begin: 0.2, end: 0),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

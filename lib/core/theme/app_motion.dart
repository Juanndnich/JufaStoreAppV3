import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class AppMotion {
  const AppMotion._();

  static const Duration splash = Duration(milliseconds: 800);
  static const Duration pageTransition = Duration(milliseconds: 340);
  static const Duration pageReverse = Duration(milliseconds: 260);
  static const Duration tabTransition = Duration(milliseconds: 280);
  static const Duration cardStagger = Duration(milliseconds: 45);
  static const Duration cardEntrance = Duration(milliseconds: 320);
  static const Duration microPress = Duration(milliseconds: 110);
  static const Duration dialog = Duration(milliseconds: 260);
  static const Duration bannerSlide = Duration(milliseconds: 280);
  static const Duration bannerHold = Duration(seconds: 3);
  static const Duration chartGrow = Duration(milliseconds: 480);

  static const Curve defaultCurve = Curves.easeOutCubic;
  static const Curve smoothCurve = Curves.easeOutQuart;
  static const Curve bounceCurve = Curves.easeOutBack;

  static CustomTransitionPage<T> buildTransitionPage<T>({
    required LocalKey key,
    required Widget child,
  }) {
    return CustomTransitionPage<T>(
      key: key,
      child: child,
      transitionDuration: pageTransition,
      reverseTransitionDuration: pageReverse,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final primaryCurved = CurvedAnimation(
          parent: animation,
          curve: smoothCurve,
          reverseCurve: Curves.easeInCubic,
        );
        final secondaryCurved = CurvedAnimation(
          parent: secondaryAnimation,
          curve: smoothCurve,
        );

        final inSlide = Tween<Offset>(
          begin: const Offset(0.08, 0),
          end: Offset.zero,
        ).animate(primaryCurved);
        final inScale = Tween<double>(
          begin: 0.97,
          end: 1.0,
        ).animate(primaryCurved);

        final outSlide = Tween<Offset>(
          begin: Offset.zero,
          end: const Offset(-0.04, 0),
        ).animate(secondaryCurved);
        final outScale = Tween<double>(
          begin: 1.0,
          end: 0.975,
        ).animate(secondaryCurved);

        return SlideTransition(
          position: outSlide,
          child: ScaleTransition(
            scale: outScale,
            child: FadeTransition(
              opacity: primaryCurved,
              child: SlideTransition(
                position: inSlide,
                child: ScaleTransition(scale: inScale, child: child),
              ),
            ),
          ),
        );
      },
    );
  }
}

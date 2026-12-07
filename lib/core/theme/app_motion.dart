import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class AppMotion {
  const AppMotion._();

  static const Duration splash = Duration(milliseconds: 1150);
  static const Duration pageTransition = Duration(milliseconds: 240);
  static const Duration pageReverse = Duration(milliseconds: 200);
  static const Duration tabTransition = Duration(milliseconds: 190);
  static const Duration cardStagger = Duration(milliseconds: 38);
  static const Duration cardEntrance = Duration(milliseconds: 260);
  static const Duration microPress = Duration(milliseconds: 100);
  static const Duration dialog = Duration(milliseconds: 220);
  static const Duration bannerSlide = Duration(milliseconds: 240);
  static const Duration bannerHold = Duration(seconds: 3);
  static const Duration chartGrow = Duration(milliseconds: 420);

  static const Curve defaultCurve = Curves.easeOutCubic;
  static const Curve smoothCurve = Curves.easeOutQuart;
  static const Curve bounceCurve = Curves.easeOutBack;

  /// Clean zero-ghosting transition designed for transparent scaffolds over
  /// [SeamlessBannerBackground]: outgoing screen fades out quickly in the first
  /// 35% while the incoming screen glides up smoothly from 20% to 100%.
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
        final fadeIn = CurvedAnimation(
          parent: animation,
          curve: const Interval(0.18, 1.0, curve: Curves.easeOutCubic),
          reverseCurve: const Interval(0.0, 0.75, curve: Curves.easeInCubic),
        );
        final slideIn = Tween<Offset>(
          begin: const Offset(0, 0.028),
          end: Offset.zero,
        ).animate(
          CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          ),
        );
        final fadeOut = Tween<double>(begin: 1.0, end: 0.0).animate(
          CurvedAnimation(
            parent: secondaryAnimation,
            curve: const Interval(0.0, 0.35, curve: Curves.easeOut),
          ),
        );

        return RepaintBoundary(
          child: FadeTransition(
            opacity: fadeOut,
            child: FadeTransition(
              opacity: fadeIn,
              child: SlideTransition(position: slideIn, child: child),
            ),
          ),
        );
      },
    );
  }
}

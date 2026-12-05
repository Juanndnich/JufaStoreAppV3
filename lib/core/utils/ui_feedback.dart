import 'dart:async';
import 'package:flutter/services.dart';

/// Centralized tactile + audio click feedback for every interactive button.
class UiFeedback {
  const UiFeedback._();

  /// Crisp system click sound + light haptic impact for primary/action buttons.
  static void click() {
    unawaited(SystemSound.play(SystemSoundType.click));
    unawaited(HapticFeedback.lightImpact());
  }

  /// Crisp system click sound + subtle selection tick for tabs/chips/switches.
  static void softClick() {
    unawaited(SystemSound.play(SystemSoundType.click));
    unawaited(HapticFeedback.selectionClick());
  }

  /// Crisp system click sound + medium haptic impact for destructive/confirm actions.
  static void heavyClick() {
    unawaited(SystemSound.play(SystemSoundType.click));
    unawaited(HapticFeedback.mediumImpact());
  }
}

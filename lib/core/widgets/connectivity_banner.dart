import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../services/connectivity_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import '../theme/app_typography.dart';

class ConnectivityBannerOverlay extends ConsumerStatefulWidget {
  const ConnectivityBannerOverlay({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<ConnectivityBannerOverlay> createState() =>
      _ConnectivityBannerOverlayState();
}

class _ConnectivityBannerOverlayState
    extends ConsumerState<ConnectivityBannerOverlay> {
  bool _visible = false;
  bool _isOnline = true;
  bool _hasSeenInitial = false;
  Timer? _hideTimer;

  void _showBanner(bool online) {
    _hideTimer?.cancel();
    setState(() {
      _isOnline = online;
      _visible = true;
    });
    _hideTimer = Timer(AppMotion.bannerHold, () {
      if (mounted) {
        setState(() => _visible = false);
      }
    });
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<bool>>(internetStatusProvider, (prev, next) {
      final online = next.valueOrNull;
      if (online == null) return;
      if (!_hasSeenInitial) {
        _hasSeenInitial = true;
        if (!online) {
          _showBanner(false);
        }
        return;
      }
      final prevOnline = prev?.valueOrNull;
      if (prevOnline != online) {
        _showBanner(online);
      }
    });

    return Stack(
      children: [
        widget.child,
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: SafeArea(
            bottom: false,
            child: IgnorePointer(
              ignoring: !_visible,
              child: AnimatedSlide(
                offset: _visible ? Offset.zero : const Offset(0, -1.4),
                duration: AppMotion.bannerSlide,
                curve: AppMotion.defaultCurve,
                child: AnimatedOpacity(
                  opacity: _visible ? 1.0 : 0.0,
                  duration: AppMotion.bannerSlide,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: Material(
                      color: Colors.transparent,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color:
                              _isOnline ? AppColors.bgCard : AppColors.bgCard,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color:
                                _isOnline
                                    ? AppColors.limeBorder
                                    : AppColors.warningBorder,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.35),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Icon(
                              _isOnline
                                  ? LucideIcons.wifi
                                  : LucideIcons.wifiOff,
                              size: 16,
                              color:
                                  _isOnline
                                      ? AppColors.accentLime
                                      : AppColors.warningText,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                _isOnline
                                    ? 'Terhubung ke internet  |  Siap sinkron'
                                    : 'Anda sedang offline  |  Data disimpan lokal',
                                style: AppTypography.caption.copyWith(
                                  color:
                                      _isOnline
                                          ? AppColors.accentLime
                                          : AppColors.warningText,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

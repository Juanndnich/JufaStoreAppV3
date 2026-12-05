import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';
import '../theme/theme_controller.dart';

/// Displays the user's selected MP4 / GIF / WEBP / JPG / PNG banner merged
/// seamlessly into the app background without any hard rectangular edges.
class SeamlessBannerBackground extends ConsumerStatefulWidget {
  const SeamlessBannerBackground({
    super.key,
    required this.child,
    this.height = 300,
    this.forceShow = false,
  });

  final Widget child;
  final double height;
  final bool forceShow;

  @override
  ConsumerState<SeamlessBannerBackground> createState() =>
      _SeamlessBannerBackgroundState();
}

class _SeamlessBannerBackgroundState
    extends ConsumerState<SeamlessBannerBackground> {
  VideoPlayerController? _videoCtrl;
  String _loadedPath = '';

  bool _isVideo(String path) {
    final lower = path.toLowerCase();
    return lower.endsWith('.mp4') ||
        lower.endsWith('.mov') ||
        lower.endsWith('.webm') ||
        lower.endsWith('.mkv');
  }

  Future<void> _syncVideoController(String path) async {
    if (_loadedPath == path) return;
    _loadedPath = path;

    final prev = _videoCtrl;
    _videoCtrl = null;
    await prev?.dispose();

    if (path.isEmpty || !_isVideo(path)) {
      if (mounted) setState(() {});
      return;
    }

    final file = File(path);
    if (!await file.exists()) {
      if (mounted) setState(() {});
      return;
    }

    try {
      final ctrl = VideoPlayerController.file(file);
      await ctrl.initialize();
      await ctrl.setLooping(true);
      await ctrl.setVolume(0);
      await ctrl.play();
      if (mounted && _loadedPath == path) {
        setState(() => _videoCtrl = ctrl);
      } else {
        await ctrl.dispose();
      }
    } catch (_) {
      if (mounted) setState(() {});
    }
  }

  @override
  void dispose() {
    _videoCtrl?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appearance = ref.watch(appAppearanceProvider);
    final shouldShow =
        appearance.hasBannerFile &&
        (widget.forceShow || appearance.bannerGlobalEnabled);

    if (shouldShow) {
      _syncVideoController(appearance.bannerPath);
    } else if (_loadedPath.isNotEmpty) {
      _syncVideoController('');
    }

    final scaffoldBg = Theme.of(context).scaffoldBackgroundColor;

    return Stack(
      children: [
        Positioned.fill(child: ColoredBox(color: scaffoldBg)),
        if (shouldShow)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: widget.height,
            child: IgnorePointer(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _buildMediaLayer(appearance.bannerPath),
                  // Darkness overlay controlled by user slider for text legibility
                  ColoredBox(
                    color: scaffoldBg.withValues(
                      alpha: appearance.bannerOverlayOpacity,
                    ),
                  ),
                  // Seamless vertical fade straight into scaffold background
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: const [0.0, 0.55, 1.0],
                        colors: [
                          scaffoldBg.withValues(alpha: 0.08),
                          scaffoldBg.withValues(alpha: 0.55),
                          scaffoldBg,
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          // Subtle ambient accent glow when no custom media banner is set
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 220,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      appearance.accentColor1.withValues(alpha: 0.10),
                      scaffoldBg.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
          ),
        widget.child,
      ],
    );
  }

  Widget _buildMediaLayer(String path) {
    if (_isVideo(path)) {
      final ctrl = _videoCtrl;
      if (ctrl != null && ctrl.value.isInitialized) {
        return FittedBox(
          fit: BoxFit.cover,
          clipBehavior: Clip.hardEdge,
          child: SizedBox(
            width: ctrl.value.size.width,
            height: ctrl.value.size.height,
            child: VideoPlayer(ctrl),
          ),
        );
      }
      return const SizedBox.shrink();
    }

    final file = File(path);
    if (!file.existsSync()) return const SizedBox.shrink();
    return Image.file(
      file,
      fit: BoxFit.cover,
      gaplessPlayback: true,
      errorBuilder: (_, __, ___) => const SizedBox.shrink(),
    );
  }
}

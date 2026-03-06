import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../../core/widget_registry.dart';

// ─────────────────────────────────────────────────────────────────────────────
// videoBuilder
// ─────────────────────────────────────────────────────────────────────────────

/// Builds an inline video player using the `video_player` package.
///
/// ### Supported props
///
/// | Key | Type | Default | Description |
/// |---|---|---|---|
/// | `url` | `String` | — | Network video URL (mp4, m3u8, etc.) |
/// | `asset` | `String` | — | Asset path (alternative to `url`) |
/// | `autoPlay` | `bool` | `false` | Start playing immediately |
/// | `looping` | `bool` | `false` | Loop the video |
/// | `aspectRatio` | `double` | `16/9` | Width / height ratio |
/// | `showControls` | `bool` | `true` | Play/pause button + progress bar |
/// | `borderRadius` | `double` | `0` | Clip radius |
/// | `muted` | `bool` | `false` | Start muted |
///
/// ### Example JSON
///
/// ```json
/// {
///   "type": "video",
///   "props": {
///     "url": "https://example.com/clip.mp4",
///     "autoPlay": false,
///     "aspectRatio": 1.78,
///     "showControls": true
///   }
/// }
/// ```
Widget videoBuilder(Map<String, dynamic> props, List<Widget> children) {
  return _VideoWidget(props: props);
}

// ── StatefulWidget internals ──────────────────────────────────────────────────

class _VideoWidget extends StatefulWidget {
  final Map<String, dynamic> props;
  const _VideoWidget({required this.props});

  @override
  State<_VideoWidget> createState() => _VideoWidgetState();
}

class _VideoWidgetState extends State<_VideoWidget> {
  VideoPlayerController? _controller;
  bool _initialized = false;
  String? _error;

  String? get _url => widget.props['url'] as String?;
  String? get _asset => widget.props['asset'] as String?;
  bool get _autoPlay => widget.props['autoPlay'] == true;
  bool get _looping => widget.props['looping'] == true;
  bool get _showControls => widget.props['showControls'] != false;
  bool get _muted => widget.props['muted'] == true;
  double get _ratio =>
      (widget.props['aspectRatio'] as num?)?.toDouble() ?? 16 / 9;
  double get _radius =>
      (widget.props['borderRadius'] as num?)?.toDouble() ?? 0;

  @override
  void initState() {
    super.initState();
    _initController();
  }

  Future<void> _initController() async {
    try {
      final VideoPlayerController ctrl;
      if (_asset != null) {
        ctrl = VideoPlayerController.asset(_asset!);
      } else if (_url != null && _url!.isNotEmpty) {
        ctrl = VideoPlayerController.networkUrl(Uri.parse(_url!));
      } else {
        setState(() => _error = 'No video source provided.');
        return;
      }

      _controller = ctrl;
      await ctrl.initialize();
      ctrl.setLooping(_looping);
      if (_muted) ctrl.setVolume(0);
      if (_autoPlay) ctrl.play();
      if (mounted) setState(() => _initialized = true);
    } catch (e) {
      if (mounted) setState(() => _error = 'Failed to load video: $e');
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) return _errorWidget(_error!);
    if (!_initialized) return _loadingWidget();

    final ctrl = _controller!;

    Widget player = AspectRatio(
      aspectRatio: _ratio,
      child: VideoPlayer(ctrl),
    );

    if (_showControls) {
      player = _ControlsOverlay(controller: ctrl, child: player);
    }

    if (_radius > 0) {
      player = ClipRRect(
          borderRadius: BorderRadius.circular(_radius), child: player);
    }

    return player;
  }

  Widget _loadingWidget() => AspectRatio(
        aspectRatio: _ratio,
        child: Container(
          color: Colors.black87,
          child: const Center(
            child: CircularProgressIndicator(color: Colors.white),
          ),
        ),
      );

  Widget _errorWidget(String message) => AspectRatio(
        aspectRatio: _ratio,
        child: Container(
          color: Colors.grey.shade900,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.videocam_off, color: Colors.white54, size: 40),
                const SizedBox(height: 8),
                Text(message,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white54, fontSize: 12)),
              ],
            ),
          ),
        ),
      );
}

// ── Controls overlay ──────────────────────────────────────────────────────────

class _ControlsOverlay extends StatefulWidget {
  final VideoPlayerController controller;
  final Widget child;

  const _ControlsOverlay({required this.controller, required this.child});

  @override
  State<_ControlsOverlay> createState() => _ControlsOverlayState();
}

class _ControlsOverlayState extends State<_ControlsOverlay> {


  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onVideoUpdate);
  }

  void _onVideoUpdate() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onVideoUpdate);
    super.dispose();
  }

  void _toggle() {
    final ctrl = widget.controller;
    setState(() {
      ctrl.value.isPlaying ? ctrl.pause() : ctrl.play();
    });
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = widget.controller;
    final pos = ctrl.value.position;
    final dur = ctrl.value.duration;

    String _fmt(Duration d) {
      final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
      final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
      return '$m:$s';
    }

    return GestureDetector(
      onTap: _toggle,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          widget.child,
          // Semi-transparent controls bar
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Colors.black54],
              ),
            ),
            padding: const EdgeInsets.fromLTRB(12, 20, 12, 6),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Seek bar
                VideoProgressIndicator(ctrl,
                    allowScrubbing: true,
                    colors: VideoProgressColors(
                      playedColor: Colors.white,
                      backgroundColor: Colors.white24,
                      bufferedColor: Colors.white38,
                    )),
                const SizedBox(height: 4),
                // Play/pause + time
                Row(
                  children: [
                    GestureDetector(
                      onTap: _toggle,
                      child: Icon(
                        ctrl.value.isPlaying ? Icons.pause : Icons.play_arrow,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${_fmt(pos)} / ${_fmt(dur)}',
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                    ),
                    const Spacer(),
                    // Mute toggle
                    GestureDetector(
                      onTap: () => setState(() {
                        ctrl.setVolume(ctrl.value.volume > 0 ? 0 : 1);
                      }),
                      child: Icon(
                        ctrl.value.volume > 0
                            ? Icons.volume_up
                            : Icons.volume_off,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Registration ──────────────────────────────────────────────────────────────

/// Registers [videoBuilder] under the type `"video"`.
///
/// Requires the `"url"` prop (or `"asset"`).  Missing `"url"` will display
/// an engine error widget instead of crashing.
void registerVideoWidget(WidgetRegistry registry) {
  registry.register(
    WidgetDefinition(
      type: 'video',
      builder: videoBuilder,
      defaultProps: const {
        'autoPlay': false,
        'looping': false,
        'showControls': true,
        'aspectRatio': 1.7778, // 16:9
        'muted': false,
        'borderRadius': 0,
      },
      requiredProps: ['url'],
    ),
    overwrite: true,
  );
}


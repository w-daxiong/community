import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'dart:async';

import 'package:cached_video_player_plus/cached_video_player_plus.dart';
import 'package:video_player/video_player.dart';

import '../config/app_config.dart';

class GlobalVideoPlayer extends StatefulWidget {
  final String videoUrl;
  // 【新增】接收外部传进来的初始播放进度
  final Duration? initialPosition;

  const GlobalVideoPlayer({super.key, required this.videoUrl, this.initialPosition});

  @override
  State<GlobalVideoPlayer> createState() => _GlobalVideoPlayerState();
}

class _GlobalVideoPlayerState extends State<GlobalVideoPlayer> {
  CachedVideoPlayerPlus? _cachedPlayer;
  VideoPlayerController? _controller;

  bool _showControls = true;
  Timer? _hideTimer;
  bool _isFullscreen = false;

  @override
  void initState() {
    super.initState();
    _initPlayer();
  }

  Future<void> _initPlayer() async {
    _cachedPlayer = CachedVideoPlayerPlus.networkUrl(
      Uri.parse(widget.videoUrl),
      invalidateCacheIfOlderThan: const Duration(days: AppConfig.videoCacheDays),
    );

    await _cachedPlayer!.initialize();

    if (mounted) {
      setState(() {
        _controller = _cachedPlayer!.controller;
      });

      // 【关键续播逻辑】如果外面传了进度进来，初始化后立刻跳到该进度！
      if (widget.initialPosition != null) {
        await _controller!.seekTo(widget.initialPosition!);
      }

      _controller!.play();
      _startHideTimer();
    }
  }

  // ... (省略中间保持不变的 _startHideTimer, _toggleControls, _skip, _toggleFullScreen 等方法，和之前一模一样) ...
  void _startHideTimer() {
    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(seconds: 3), () {
      if (mounted && _controller != null && _controller!.value.isPlaying) {
        setState(() => _showControls = false);
      }
    });
  }

  void _toggleControls() {
    setState(() => _showControls = !_showControls);
    if (_showControls) _startHideTimer();
  }

  void _skip(int seconds) {
    if (_controller == null) return;
    final newPosition = _controller!.value.position + Duration(seconds: seconds);
    _controller!.seekTo(newPosition);
    _startHideTimer();
  }

  void _toggleFullScreen() {
    setState(() {
      _isFullscreen = !_isFullscreen;
    });

    if (_isFullscreen) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
    } else {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
      ]);
    }
    _startHideTimer();
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    _cachedPlayer?.dispose();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    super.dispose();
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    String twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60));
    String twoDigitSeconds = twoDigits(duration.inSeconds.remainder(60));
    return "$twoDigitMinutes:$twoDigitSeconds";
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      // 【新增】拦截物理返回键或侧滑返回，把进度传回去
      value: SystemUiOverlayStyle.light,
      child: WillPopScope(
        onWillPop: () async {
          Get.back(result: _controller?.value.position);
          return false;
        },
        child: Scaffold(
          // ... 下面的 Scaffold 内容和你之前的代码完全一样，只有左上角返回按钮改一下
          backgroundColor: Colors.black,
          body: SizedBox.expand(
            child: Stack(
              fit: StackFit.expand,
              children: [
                Center(
                  child: _controller != null && _controller!.value.isInitialized
                      ? AspectRatio(
                    aspectRatio: _controller!.value.aspectRatio,
                    child: VideoPlayer(_controller!),
                  )
                      : const CircularProgressIndicator(color: Color(0xFFF96E8E)),
                ),

                if (_controller != null) ...[
                  Positioned.fill(
                    child: GestureDetector(
                      onTap: _toggleControls,
                      behavior: HitTestBehavior.opaque,
                    ),
                  ),
                  AnimatedBuilder(
                    animation: _controller!,
                    builder: (context, child) {
                      final value = _controller!.value;
                      final isPlaying = value.isPlaying;
                      final showUI = _showControls || !isPlaying;

                      double bufferedPercent = 0.0;
                      if (value.buffered.isNotEmpty) {
                        final bufferedEnd = value.buffered.last.end.inMilliseconds.toDouble();
                        final duration = value.duration.inMilliseconds.toDouble();
                        if (duration > 0) bufferedPercent = (bufferedEnd / duration).clamp(0.0, 1.0);
                      }

                      return Stack(
                        fit: StackFit.expand,
                        children: [
                          Positioned(
                            top: 0, left: 0, right: 0,
                            child: AnimatedOpacity(
                              opacity: showUI ? 1.0 : 0.0,
                              duration: const Duration(milliseconds: 250),
                              child: IgnorePointer(
                                ignoring: !showUI,
                                child: Container(
                                  height: 110,
                                  padding: EdgeInsets.only(top: _isFullscreen ? 20 : MediaQuery.of(context).padding.top + 10, left: _isFullscreen ? 30 : 16),
                                  alignment: Alignment.topLeft,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.black.withOpacity(0.6), Colors.transparent]),
                                  ),
                                  child: GestureDetector(
                                    onTap: () {
                                      if (_isFullscreen) {
                                        _toggleFullScreen();
                                      } else {
                                        // 【关键修改】点击左上角返回时，把当前的播放进度带回去！
                                        Get.back(result: _controller?.value.position);
                                      }
                                    },
                                    child: Container(
                                      width: 36, height: 36,
                                      decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), shape: BoxShape.circle, border: Border.all(color: Colors.white.withOpacity(0.2), width: 0.5)),
                                      child: const Padding(padding: EdgeInsets.only(right: 2.0), child: Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18)),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),

                          // ... (下面的三大金刚键和底部进度条等代码，原封不动保留) ...
                          Positioned.fill(
                            child: AnimatedOpacity(
                              opacity: showUI ? 1.0 : 0.0,
                              duration: const Duration(milliseconds: 250),
                              child: IgnorePointer(
                                ignoring: !showUI,
                                child: Center(
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      _buildCenterButton(Icons.replay_10_rounded, () => _skip(-10)),
                                      const SizedBox(width: 32),
                                      _buildCenterButton(
                                        isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                                            () {
                                          isPlaying ? _controller!.pause() : _controller!.play();
                                          _startHideTimer();
                                        },
                                        size: 64,
                                      ),
                                      const SizedBox(width: 32),
                                      _buildCenterButton(Icons.forward_10_rounded, () => _skip(10)),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),

                          // --- 底部进度条区 ---
                          Positioned(
                            bottom: 0, left: 0, right: 0,
                            child: AnimatedOpacity(
                              opacity: showUI ? 1.0 : 0.0,
                              duration: const Duration(milliseconds: 250),
                              child: IgnorePointer(
                                ignoring: !showUI,
                                child: Container(
                                  padding: EdgeInsets.only(
                                      bottom: _isFullscreen ? 20 : MediaQuery.of(context).padding.bottom + 20,
                                      left: _isFullscreen ? 30 : 20,
                                      right: _isFullscreen ? 30 : 20,
                                      top: 40
                                  ),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.bottomCenter, end: Alignment.topCenter,
                                      colors: [Colors.black.withOpacity(0.8), Colors.transparent],
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Text(_formatDuration(value.position), style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w500)),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: SizedBox(
                                          height: 32,
                                          child: Stack(
                                            alignment: Alignment.center,
                                            children: [
                                              Padding(
                                                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                                                child: LayoutBuilder(
                                                  builder: (context, constraints) {
                                                    return Container(
                                                      width: constraints.maxWidth,
                                                      height: 4,
                                                      alignment: Alignment.centerLeft,
                                                      decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(2)),
                                                      child: Container(width: constraints.maxWidth * bufferedPercent, height: 4, decoration: BoxDecoration(color: Colors.white.withOpacity(0.5), borderRadius: BorderRadius.circular(2))),
                                                    );
                                                  },
                                                ),
                                              ),
                                              SliderTheme(
                                                data: SliderThemeData(trackHeight: 4, thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8), overlayShape: const RoundSliderOverlayShape(overlayRadius: 16), activeTrackColor: const Color(0xFFF96E8E), inactiveTrackColor: Colors.transparent, thumbColor: const Color(0xFFF96E8E)),
                                                child: Slider(
                                                  value: value.position.inMilliseconds.toDouble().clamp(0.0, value.duration.inMilliseconds.toDouble() > 0 ? value.duration.inMilliseconds.toDouble() : 1.0),
                                                  max: value.duration.inMilliseconds.toDouble() > 0 ? value.duration.inMilliseconds.toDouble() : 1.0,
                                                  onChanged: (pos) {
                                                    _controller!.seekTo(Duration(milliseconds: pos.toInt()));
                                                    _startHideTimer();
                                                  },
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Text(_formatDuration(value.duration), style: const TextStyle(color: Colors.white70, fontSize: 15, fontWeight: FontWeight.w500)),
                                      const SizedBox(width: 16),
                                      GestureDetector(
                                        onTap: _toggleFullScreen,
                                        child: Icon(_isFullscreen ? Icons.fullscreen_exit_rounded : Icons.fullscreen_rounded, color: Colors.white, size: 26),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCenterButton(IconData icon, VoidCallback onTap, {double size = 48}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(width: size, height: size, decoration: BoxDecoration(color: Colors.black.withOpacity(0.4), shape: BoxShape.circle), child: Icon(icon, color: Colors.white, size: size * 0.55)),
    );
  }
}
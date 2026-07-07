import 'package:flutter/material.dart';
import 'package:get/get.dart';

// 【引入最新版缓存与播放器】
import 'package:cached_video_player_plus/cached_video_player_plus.dart';
import 'package:video_player/video_player.dart';

import 'global_cached_image.dart';
import 'global_video_player.dart';
import '../config/app_config.dart'; // 【引入全局配置】(注意你的相对路径是否正确)

class InlineVideoPlayer extends StatefulWidget {
  final String videoUrl;
  final String coverUrl;
  final String duration;
  final String views;

  const InlineVideoPlayer({
    super.key,
    required this.videoUrl,
    required this.coverUrl,
    required this.duration,
    required this.views,
  });

  @override
  State<InlineVideoPlayer> createState() => _InlineVideoPlayerState();
}

class _InlineVideoPlayerState extends State<InlineVideoPlayer> {
  // 适配 4.1.0 的双控制器架构
  CachedVideoPlayerPlus? _cachedPlayer;
  VideoPlayerController? _controller;

  bool _isPlayingInline = false;

  Future<void> _startInlinePlay() async {
    setState(() {
      _isPlayingInline = true;
    });

    _cachedPlayer = CachedVideoPlayerPlus.networkUrl(
      Uri.parse(widget.videoUrl),
      // 【使用全局配置的缓存天数】
      invalidateCacheIfOlderThan: const Duration(days: AppConfig.videoCacheDays),
    );

    await _cachedPlayer!.initialize();

    if (mounted) {
      setState(() {
        _controller = _cachedPlayer!.controller;
      });
      _controller!.play();
      _controller!.setLooping(true);
    }
  }

  // 【双向接力核心逻辑】去全屏观看
  void _goToFullScreen() async {
    // 1. 获取当前小窗口播放到了几秒，并暂停小窗口
    final currentPosition = _controller?.value.position;
    _controller?.pause();

    // 2. 带着进度跳转到全屏，并且使用 await 等待用户从全屏回来！
    final returnPosition = await Get.to(
          () => GlobalVideoPlayer(
        videoUrl: widget.videoUrl,
        initialPosition: currentPosition, // 把进度传给大屏幕
      ),
      transition: Transition.fadeIn,
    );

    // 3. 用户从全屏退出来了！拿到了全屏播放的最新进度
    if (returnPosition != null && returnPosition is Duration && mounted && _controller != null) {
      // 让小卡片视频跳转到全屏退出的那一刻
      await _controller!.seekTo(returnPosition);
      // 可以选择是否让小窗继续播放（这里我们选择不自动播放，等待用户点击）
      // setState(() {});
    }
  }

  @override
  void dispose() {
    _cachedPlayer?.dispose(); // 直接销毁缓存器
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isPlayingInline) {
      return GestureDetector(
        onTap: _startInlinePlay,
        child: _buildCover(),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Container(
        color: Colors.black,
        width: double.infinity,
        height: 200,
        child: Stack(
          children: [
            // ================= 1. 视频画面层 =================
            Center(
              child: _controller != null && _controller!.value.isInitialized
                  ? AspectRatio(
                aspectRatio: _controller!.value.aspectRatio,
                child: VideoPlayer(_controller!), // 使用原生渲染
              )
                  : const CircularProgressIndicator(color: Color(0xFFF96E8E)),
            ),

            // ================= 2. 暂停/播放交互层 =================
            if (_controller != null)
              Positioned.fill(
                // 【修复Bug】使用 AnimatedBuilder 实时监听底层状态
                child: AnimatedBuilder(
                  animation: _controller!,
                  builder: (context, child) {
                    final isPlaying = _controller!.value.isPlaying;
                    return GestureDetector(
                      behavior: HitTestBehavior.opaque, // 确保手势能穿透并铺满全屏
                      onTap: () {
                        // 无论当前什么状态，点击就反转状态
                        isPlaying ? _controller!.pause() : _controller!.play();
                      },
                      child: Stack(
                        children: [
                          // 只有在真实暂停时，才显示中间的播放按钮
                          if (!isPlaying)
                            const Center(
                              child: Icon(Icons.play_arrow_rounded, color: Colors.white70, size: 50),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),

            // ================= 3. 全屏按钮层 =================
            if (_controller != null)
              Positioned(
                right: 8, bottom: 8,
                child: GestureDetector(
                  onTap: _goToFullScreen,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(color: Colors.black.withOpacity(0.5), shape: BoxShape.circle),
                    child: const Icon(Icons.fullscreen_rounded, color: Colors.white, size: 20),
                  ),
                ),
              )
          ],
        ),
      ),
    );
  }

  Widget _buildCover() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Stack(
        alignment: Alignment.center,
        children: [
          GlobalCachedImage(
              imageUrl: widget.coverUrl,
              width: double.infinity,
              height: 200,
              fit: BoxFit.cover
          ),
          Positioned(bottom: 0, left: 0, right: 0, child: Container(height: 60, decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.bottomCenter, end: Alignment.topCenter, colors: [Colors.black.withOpacity(0.7), Colors.transparent])))),
          Container(width: 44, height: 44, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle), child: const Icon(Icons.play_arrow_rounded, color: Color(0xFFF96E8E), size: 28)),
          Positioned(left: 12, bottom: 12, child: Row(children: [const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 16), const SizedBox(width: 2), Text(widget.views, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold))])),
          Positioned(right: 12, bottom: 12, child: Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2), decoration: BoxDecoration(color: Colors.black.withOpacity(0.5), borderRadius: BorderRadius.circular(4)), child: Text(widget.duration, style: const TextStyle(color: Colors.white, fontSize: 10)))),
        ],
      ),
    );
  }
}
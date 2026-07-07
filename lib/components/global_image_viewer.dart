import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class GlobalImageViewer extends StatefulWidget {
  final List<String> images;
  final int initialIndex;

  const GlobalImageViewer({super.key, required this.images, this.initialIndex = 0});

  @override
  State<GlobalImageViewer> createState() => _GlobalImageViewerState();
}

class _GlobalImageViewerState extends State<GlobalImageViewer> {
  late PageController _pageController;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      // 强制状态栏（时间、电量）变成白色
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          children: [
            // 1. 图片滑动区 + 下拉关闭手势
            GestureDetector(
              // 监听垂直方向的快速滑动
              onVerticalDragEnd: (details) {
                // 如果向下滑动的速度足够快，就直接关闭页面
                if (details.primaryVelocity! > 300) {
                  Get.back();
                }
              },
              child: PageView.builder(
                controller: _pageController,
                itemCount: widget.images.length,
                onPageChanged: (index) => setState(() => _currentIndex = index),
                itemBuilder: (context, index) {
                  return InteractiveViewer(
                    minScale: 1.0,
                    maxScale: 4.0,
                    child: Center(child: Image.network(widget.images[index], fit: BoxFit.contain)),
                  );
                },
              ),
            ),

            // 2. 顶部渐变保护层 (防止纯白图片导致文字看不清)
            Positioned(
              top: 0, left: 0, right: 0,
              child: IgnorePointer( // 不拦截手势
                child: Container(
                  height: 120,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.black.withOpacity(0.6), Colors.transparent],
                    ),
                  ),
                ),
              ),
            ),

            // 3. 顶部高级操作栏
            Positioned(
              top: MediaQuery.of(context).padding.top + 10,
              left: 16, right: 16,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // 极简圆润的玻璃质感返回按钮
                  GestureDetector(
                    onTap: () => Get.back(),
                    child: Container(
                      width: 36, height: 36,
                      decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white.withOpacity(0.2), width: 0.5)
                      ),
                      // 图标稍微往左挪一点点，视觉上更居中
                      child: const Padding(
                        padding: EdgeInsets.only(right: 2.0),
                        child: Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),
                      ),
                    ),
                  ),

                  // 高级感胶囊页码指示器
                  if (widget.images.length > 1)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.4),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.white.withOpacity(0.15), width: 0.5)
                      ),
                      child: Text(
                          '${_currentIndex + 1} / ${widget.images.length}',
                          style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600, letterSpacing: 1)
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'main_controller.dart';
import 'tabs/community/community_page.dart';
import 'tabs/discover_page.dart';
import 'tabs/message_page.dart';
import 'tabs/profile_page.dart';
import 'tabs/publish_page.dart';

class MainPage extends GetView<MainController> {
  const MainPage({super.key});

  @override
  Widget build(BuildContext context) {
    const List<Widget> pages = [
      CommunityPage(),
      DiscoverPage(),
      MessagePage(),
      ProfilePage(),
    ];

    return PopScope(
      canPop: false,
      onPopInvoked: (bool didPop) {
        if (didPop) return;
        if (controller.lastPopTime == null ||
            DateTime.now().difference(controller.lastPopTime!) > const Duration(seconds: 2)) {
          controller.lastPopTime = DateTime.now();
          Get.rawSnackbar(
            message: '再按一次退出社邻',
            duration: const Duration(seconds: 2),
            snackPosition: SnackPosition.BOTTOM,
            margin: const EdgeInsets.only(bottom: 80, left: 20, right: 20),
            borderRadius: 12,
          );
        } else {
          SystemNavigator.pop();
        }
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
          systemNavigationBarColor: Colors.white,
        ),
        child: Scaffold(
          extendBody: true,
          backgroundColor: const Color(0xFFF8F9FA),
          body: Obx(() => IndexedStack(
            index: controller.currentIndex.value,
            children: pages,
          )),

          // 底部自定义导航栏
          bottomNavigationBar: Container(
            padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom), // 适配底部小黑条
            decoration: BoxDecoration(
              color: Colors.white, // 纯白背景
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 24,
                  offset: const Offset(0, -8),
                ),
              ],
            ),
            child: SizedBox(
              height: 64.0, // 增加了一点高度，让布局更舒展
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  _buildNavItem(Icons.home_rounded, Icons.home_outlined, '社区', 0),
                  _buildNavItem(Icons.explore_rounded, Icons.explore_outlined, '发现', 1),

                  // 中间呼吸发光的发布按钮
                  _buildPublishButton(),

                  // 带有消息红点提示的 Item
                  _buildNavItem(Icons.chat_bubble_rounded, Icons.chat_bubble_outline_rounded, '消息', 2, badgeCount: 3),
                  _buildNavItem(Icons.person_rounded, Icons.person_outline, '我的', 3),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // 构建普通 Tab Item (支持红点 Badge)
  Widget _buildNavItem(IconData activeIcon, IconData inactiveIcon, String label, int index, {int badgeCount = 0}) {
    // 选中为注册页蓝紫，未选中为高级灰
    const Color primaryColor = Color(0xFF6366F1);
    const Color inactiveGrey = Color(0xFF9CA3AF);

    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => controller.changeTab(index),
        child: Obx(() {
          final isSelected = controller.currentIndex.value == index;
          final color = isSelected ? primaryColor : inactiveGrey;

          return Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(isSelected ? activeIcon : inactiveIcon, color: color, size: 26),
                  // 消息红点 Badge
                  if (badgeCount > 0)
                    Positioned(
                      right: -6,
                      top: -4,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFF6B6B), // 登录页的粉红色红点
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 1.5),
                        ),
                        child: Text(
                          badgeCount > 99 ? '99+' : badgeCount.toString(),
                          style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold, height: 1),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 11,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  // 构建中间凸起的发布按钮组合
  Widget _buildPublishButton() {
    return Expanded(
      child: Stack(
        clipBehavior: Clip.none, // 【关键】允许超出父组件范围，顶部才不会被切断
        alignment: Alignment.center,
        children: [
          const Positioned(
            bottom: 10,
            child: Text(
              '发布',
              style: TextStyle(
                color: Color(0xFF1A1A1A), // 深黑色突出显示
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Positioned(
            top: -14,
            child: AnimatedPublishButton(
              onTap: () {
                Get.to(() => const PublishPage(), fullscreenDialog: true);
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// =========================================
/// 核心动效：纯上下悬浮滑动（不放大不缩小）
/// =========================================
class AnimatedPublishButton extends StatefulWidget {
  final VoidCallback onTap;
  const AnimatedPublishButton({super.key, required this.onTap});

  @override
  State<AnimatedPublishButton> createState() => _AnimatedPublishButtonState();
}

class _AnimatedPublishButtonState extends State<AnimatedPublishButton> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _translateYAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true); // reverse: true 是平滑往返的关键，不会突然跳回原点

    _translateYAnimation = Tween<double>(begin: 0.0, end: -6.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOutSine),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _translateYAnimation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _translateYAnimation.value),
          child: GestureDetector(
            onTap: widget.onTap,
            behavior: HitTestBehavior.opaque,
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                // 蓝紫和粉红的融合渐变色
                gradient: const LinearGradient(
                  colors: [Color(0xFFFF6B6B), Color(0xFF6366F1)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF6366F1).withOpacity(0.35),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(Icons.add_rounded, color: Colors.white, size: 30),
            ),
          ),
        );
      },
    );
  }
}
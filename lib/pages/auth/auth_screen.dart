import 'package:flutter/material.dart';
import 'login_page.dart';
import 'register_page.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.animation?.addListener(() {
      int newIndex = _tabController.animation!.value.round();
      if (_currentIndex != newIndex) {
        setState(() => _currentIndex = newIndex);
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // 修改 auth_screen.dart 中的 build 方法
  @override
  Widget build(BuildContext context) {
    final isLogin = _currentIndex == 0;
    // 【新增】获取当前键盘是否弹起的状态
    final isKeyboardOpen = MediaQuery.of(context).viewInsets.bottom > 60;

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        body: Stack(
          children: [
            _buildBackground(isLogin),
            SafeArea(
              bottom: false,
              child: Column(
                children: [
                  AnimatedSize(
                    duration: const Duration(milliseconds: 100),
                    curve: Curves.easeOutCubic, // 先快后慢的减速曲线
                    child: isKeyboardOpen
                    // 如果键盘打开了，就把 Logo 区域变成高度为 0，腾出空间
                        ? const SizedBox(width: double.infinity, height: 0)
                    // 键盘没打开时，正常显示 Logo
                        : _buildLogoSection(isLogin),
                  ),
                  Expanded(
                    child: _buildFormCard(isLogin),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBackground(bool isLogin) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.38,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isLogin
              ? const [Color(0xFFFF6B6B), Color(0xFFFF9A9A), Color(0xFFFFFFFF)]
              : const [Color(0xFF6366F1), Color(0xFF9B8FFE), Color(0xFFFFFFFF)],
          stops: const [0.0, 0.55, 1.0],
        ),
      ),
    );
  }

  Widget _buildLogoSection(bool isLogin) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 12), // 减小上下边距
      child: Column(
        children: [
          // App 图标缩小
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18), // 圆角调小
              boxShadow: [
                BoxShadow(
                  color: (isLogin ? const Color(0xFFFF6B6B) : const Color(0xFF6366F1)).withOpacity(0.3),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Icon(
              Icons.people_alt_rounded,
              size: 32, // 图标调小
              color: isLogin ? const Color(0xFFFF6B6B) : const Color(0xFF6366F1),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            '社邻',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 28, // 字体调小
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            '连接你身边的每一个人',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 13, // 字体调小
              fontWeight: FontWeight.w400,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormCard(bool isLogin) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(32),
          topRight: Radius.circular(32),
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0x18000000),
            blurRadius: 30,
            offset: Offset(0, -10),
          ),
        ],
      ),
      child: Column(
        children: [
          const SizedBox(height: 24),
          _buildTabSelector(),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: const [
                LoginPage(),
                RegisterPage(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabSelector() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Container(
        height: 44,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: const Color(0xFFF6F7F8),
          borderRadius: BorderRadius.circular(12),
        ),
        // 使用 LayoutBuilder 获取准确的宽度来计算滑块位置
        child: LayoutBuilder(
          builder: (context, constraints) {
            final tabWidth = constraints.maxWidth / 2; // 两个 Tab，每个占一半宽度
            return Stack(
              children: [
                // 1. 底层的白色物理滑块动画
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 250), // 丝滑的滑动时间
                  curve: Curves.easeInOutCubic, // 舒适的减速动画曲线
                  left: _currentIndex * tabWidth, // 根据 index 动态计算左侧偏移量
                  top: 0,
                  bottom: 0,
                  width: tabWidth,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.06),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                ),
                // 2. 表层的文字与点击热区
                Row(
                  children: [
                    _buildTabItem(0, '登录'),
                    _buildTabItem(1, '注册'),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildTabItem(int index, String label) {
    final isActive = _currentIndex == index;
    final activeColor = index == 0 ? const Color(0xFFFF6B6B) : const Color(0xFF6366F1);

    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque, // 确保透明区域也能响应点击
        onTap: () {
          // 切换 Tab 时主动收起键盘，防止布局抽搐闪烁
          FocusScope.of(context).unfocus();
          _tabController.animateTo(index);
        },
        child: Center(
          // 使用 AnimatedDefaultTextStyle 让文字颜色和粗细的切换也变得平滑
          child: AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 200),
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 14,
              fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
              color: isActive ? activeColor : const Color(0xFF9CA3AF),
            ),
            child: Text(label),
          ),
        ),
      ),
    );
  }
}
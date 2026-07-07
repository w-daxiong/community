import 'package:community/network/http_util.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'dart:math' as Math; // 用于加载动画计算

import '../../../../routers/app_routes.dart';
import 'community_mock_data.dart';
import 'widgets/story_list_widget.dart'; // 引入分离的故事区
import 'widgets/topic_list_widget.dart'; // 引入分离的话题区
import 'widgets/post_card_widget.dart'; // 引入分离的帖子卡片

class CommunityPage extends StatefulWidget {
  const CommunityPage({super.key});

  @override
  State<CommunityPage> createState() => _CommunityPageState();
}

class _CommunityPageState extends State<CommunityPage> {
  List<dynamic> _postList = []; //推荐数据
  bool _isLoading = true; // 是否正在加载中（控制骨架屏或菊花图）
  bool _isNotLoggedIn = false; // 是否未登录 (Code 998 / 401)

  @override
  void initState() {
    super.initState();
    _fetchPostList();
  }

  Future<void> _fetchPostList() async {
    setState(() {
      _isLoading = true;
      _isNotLoggedIn = false;
    });
    try {
      final response = await HttpUtil().post(
        '/post/list',
        data: {"pageNum": 1, "pageSize": 10},
      );
      if (response.code == 998 || response.code == 999) {
        setState(() {
          _isNotLoggedIn = true;
          _isLoading = false;
        });
        return; // 拦截请求，不往下走了
      }
      if (response.code == 200) {
        setState(() {
          _postList = response.data['list'];
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: const Color(0xFFF7F8FA),
        body: Column(
          children: [
            // 顶部搜索栏
            _buildTopSearchBar(context),
            // 滑动内容区
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(top: 0, bottom: 80),
                children: [
                  const StoryListWidget(),
                  const SizedBox(height: 16),
                  const TopicListWidget(),

                  if (_isLoading)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 30),
                      child: AnimatedDotsLoader(),
                    )
                  else if (_isNotLoggedIn)
                    _buildLoginPrompt()
                  else ...[
                    // 循环渲染分离出去的 PostCardWidget
                    ..._postList.map((post) => PostCardWidget(post: post)),

                    // 底部彩色波浪加载动画
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 30),
                      child: AnimatedDotsLoader(),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 顶部渐变搜索栏 (因为涉及到安全区Padding，放在主页最合适)
  Widget _buildTopSearchBar(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 10,
        bottom: 16,
        left: 16,
        right: 16,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFF96E8E), Color(0xFFA862EA)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.search,
                    color: Colors.white.withOpacity(0.8),
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '搜索感兴趣的内容...',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.8),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 16),
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.notifications_none_rounded,
                  color: Colors.white,
                ),
              ),
              Positioned(
                right: -2,
                top: -2,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF6B6B),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xFFA862EA),
                      width: 1.5,
                    ),
                  ),
                  child: const Text(
                    '3',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      height: 1,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLoginPrompt() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
        decoration: BoxDecoration(
          color: Colors.white, // 🌟 纯白卡片底色
          borderRadius: BorderRadius.circular(24), // 大圆角显得特别温和
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFF96E8E).withOpacity(0.04), // 极其微弱的粉色环境光阴影
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min, // 🌟 卡片高度自适应内容
          children: [
            // 🌟 1. 探索/星球 图标 (比锁更加浪漫和具有探索感)
            const AnimatedExploreIcon(),
            const SizedBox(height: 24),
            const Text(
              '探索更多社区精彩',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFF2C2C2C),
                fontSize: 17,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '与万千有趣的灵魂一起分享你的日常',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey.shade400,
                fontSize: 13,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 32),
            Container(
              height: 44,
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFF96E8E), Color(0xFFA862EA)],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFF96E8E).withOpacity(0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(22),
                  ),
                ),
                onPressed: ()async {
                  await Get.toNamed(AppRoutes.auth);
                  _fetchPostList();
                },
                child: const Text(
                  '去登陆',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// 底部动态彩色加载动画组件
class AnimatedDotsLoader extends StatefulWidget {
  const AnimatedDotsLoader({super.key});

  @override
  State<AnimatedDotsLoader> createState() => _AnimatedDotsLoaderState();
}

class _AnimatedDotsLoaderState extends State<AnimatedDotsLoader>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = [
      const Color(0xFFFF6B6B),
      const Color(0xFFA862EA),
      const Color(0xFFF96E8E),
    ];
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          children: List.generate(3, (index) {
            return AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                double jump =
                    Math.sin(
                      (_controller.value * 2 * Math.pi) - (index * 1.5),
                    ) *
                    4;
                return Transform.translate(
                  offset: Offset(0, jump),
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: colors[index],
                      shape: BoxShape.circle,
                    ),
                  ),
                );
              },
            );
          }),
        ),
        const SizedBox(width: 8),
        Text(
          '加载更多...',
          style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
        ),
      ],
    );
  }
}

// 🌟 终极情绪化动效：反重力悬浮 + 呼吸微闪
class AnimatedExploreIcon extends StatefulWidget {
  const AnimatedExploreIcon({super.key});

  @override
  State<AnimatedExploreIcon> createState() => _AnimatedExploreIconState();
}

class _AnimatedExploreIconState extends State<AnimatedExploreIcon>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _floatAnimation; // 负责上下悬浮
  late Animation<double> _scaleAnimation; // 负责呼吸缩放

  @override
  void initState() {
    super.initState();
    // 🌟 1. 把动画周期拉长到 2 秒，节奏越慢，越有高级感和温柔感
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true); // 像呼吸一样往复循环

    // 🌟 2. 反重力悬浮：极其轻微的上下移动 (仅 4 个像素)
    // 配合 easeInOutSine 曲线，模拟水波或太空中的阻力感
    _floatAnimation = Tween<double>(begin: -4.0, end: 4.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOutSine),
    );

    // 🌟 3. 心脏呼吸：极其微弱的放大缩小 (0.95 倍 到 1.02 倍)
    _scaleAnimation = Tween<double>(begin: 0.95, end: 1.02).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        // 🌟 核心魔法：把“上下平移”和“缩放”叠加在一起
        return Transform.translate(
          offset: Offset(0, _floatAnimation.value),
          child: Transform.scale(
            scale: _scaleAnimation.value,
            child: child, // 这里的 child 就是下面那个 UI
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: const Color(0xFFF96E8E).withOpacity(0.08),
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.explore_rounded,
          size: 36,
          color: Color(0xFFF96E8E),
        ),
      ),
    );
  }
}

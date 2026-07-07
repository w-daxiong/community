import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:community/store/user_store.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userStore = Get.find<UserStore>();
    final double statusBarHeight = MediaQuery.of(context).padding.top;
    final double minHeaderHeight = statusBarHeight + 52.0;
    const double maxHeaderHeight = 360.0; // 稍微收敛一点头部高度，显得更紧凑

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) {
            return [
              SliverPersistentHeader(
                pinned: true,
                delegate: _ProfileHeaderDelegate(
                  minHeight: minHeaderHeight,
                  maxHeight: maxHeaderHeight,
                  statusBarHeight: statusBarHeight,
                  userStore: userStore,
                ),
              ),
              SliverPersistentHeader(
                pinned: true,
                delegate: _StickyTabBarDelegate(
                  child: Container(
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(16),
                      ),
                    ),
                    child: TabBar(
                      controller: _tabController,
                      labelColor: const Color(0xFF1A1A1A),
                      unselectedLabelColor: const Color(0xFF9CA3AF),
                      labelStyle: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                      // 去掉 bold，改用 w600 更细腻
                      unselectedLabelStyle: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w400,
                      ),
                      indicatorColor: const Color(0xFFFF2442),
                      indicatorSize: TabBarIndicatorSize.label,
                      indicatorWeight: 2.5,
                      // 指示器稍微变细一点
                      splashFactory: NoSplash.splashFactory,
                      overlayColor: WidgetStateProperty.all(Colors.transparent),
                      tabs: const [
                        Tab(text: '笔记'),
                        Tab(text: '评论'),
                        Tab(text: '收藏'),
                        Tab(text: '赞过'),
                      ],
                    ),
                  ),
                ),
              ),
            ];
          },
          body: Container(
            color: Colors.white,
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildEmptyState('记录生活，分享美好'),
                _buildEmptyState('还没有留下过评论哦'),
                _buildEmptyState('暂无收藏的笔记'),
                _buildEmptyState('还没有赞过任何内容'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(String text) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.crop_original_rounded,
          size: 60,
          color: const Color(0xFFF3F4F6),
        ), // 换了一个更简约的 Icon
        const SizedBox(height: 16),
        Text(
          text,
          style: const TextStyle(fontSize: 13, color: Color(0xFF9CA3AF)),
        ),
        const SizedBox(height: 24),
        OutlinedButton(
          onPressed: () {},
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: Color(0xFFE5E7EB), width: 0.8),
            // 边框调细
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 0),
            minimumSize: const Size(0, 32), // 按钮调精致一些
          ),
          child: const Text(
            '去发布',
            style: TextStyle(
              color: Color(0xFF1A1A1A),
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        const SizedBox(height: 100),
      ],
    );
  }
}

class _ProfileHeaderDelegate extends SliverPersistentHeaderDelegate {
  final double minHeight;
  final double maxHeight;
  final double statusBarHeight;
  final UserStore userStore;

  _ProfileHeaderDelegate({
    required this.minHeight,
    required this.maxHeight,
    required this.statusBarHeight,
    required this.userStore,
  });

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    double progress = (shrinkOffset / (maxExtent - minExtent)).clamp(0.0, 1.0);
    double contentOpacity = 1.0 - (progress * 1.8).clamp(0.0, 1.0);
    double titleOpacity = progress > 0.8
        ? ((progress - 0.8) * 5).clamp(0.0, 1.0)
        : 0.0;

    return Stack(
      fit: StackFit.expand,
      children: [
        // 1. 底层深色背景 (调柔和的深空灰紫调)
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF2C2B36), Color(0xFF1A1922)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),

        // 2. 会渐隐的大号个人信息
        Positioned(
          top: statusBarHeight + 52,
          left: 0,
          right: 0,
          child: Opacity(
            opacity: contentOpacity,
            child: _buildBigProfileInfo(),
          ),
        ),

        // 3. 顶部的导航栏
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: minHeight,
          child: Container(
            padding: EdgeInsets.only(top: statusBarHeight),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.menu, color: Colors.white, size: 24),
                  onPressed: () {},
                ),
                Expanded(
                  child: Opacity(
                    opacity: titleOpacity,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Obx(
                          () => CircleAvatar(
                            radius: 12,
                            backgroundColor: Colors.white.withOpacity(0.1),
                            backgroundImage: userStore.avatar.value.isNotEmpty
                                ? NetworkImage(userStore.avatar.value)
                                : null,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Obx(
                          () => Text(
                            userStore.nickname.value.isNotEmpty
                                ? userStore.nickname.value
                                : '社邻用户',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                _buildTopIconButton(Icons.edit_outlined, '编辑主页'),
                IconButton(
                  icon: const Icon(
                    Icons.ios_share_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                  onPressed: () {},
                ),
                const SizedBox(width: 4),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTopIconButton(IconData icon, String text) {
    return Container(
      margin: const EdgeInsets.only(right: 4),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.06), // 透明度降低，显得更通透
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.15), width: 0.5),
      ),
      child: Row(
        children: [
          Icon(icon, size: 13, color: Colors.white),
          const SizedBox(width: 4),
          Text(
            text,
            style: const TextStyle(
              fontSize: 11,
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBigProfileInfo() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // 更精致的头像：半透明细边框，高级灰底色
              Obx(
                () => Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withOpacity(0.15),
                      width: 1.5,
                    ),
                  ),
                  child: CircleAvatar(
                    radius: 34, // 稍微缩小一圈
                    backgroundColor: Colors.white.withOpacity(0.08),
                    backgroundImage: userStore.avatar.value.isNotEmpty
                        ? NetworkImage(userStore.avatar.value)
                        : null,
                    // 默认头像换成低调的线框人像
                    child: userStore.avatar.value.isEmpty
                        ? Icon(
                            Icons.person_outline,
                            color: Colors.white.withOpacity(0.6),
                            size: 32,
                          )
                        : null,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Obx(
                      () => Text(
                        userStore.nickname.value.isNotEmpty
                            ? userStore.nickname.value
                            : '社邻用户',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ), // w800改w600，告别粗鲁感
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Obx(
                      () => Text(
                        '社邻号: ${userStore.shelinNo.value.isEmpty ? "888888" : userStore.shelinNo.value}',
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.white54,
                        ), // 弱化ID颜色
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20), // 间距调优
          Row(
            children: [
              Obx(() => _buildStatItem(userStore.followingCount.value.toString(), '关注')),
              const SizedBox(width: 24),
              Obx(() => _buildStatItem(userStore.followerCount.value.toString(), '粉丝')),
              const SizedBox(width: 24),
              Obx(() => _buildStatItem(userStore.likeCollectCount.value.toString(), '获赞与收藏')),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            '点击这里，填写简介',
            style: TextStyle(fontSize: 12, color: Colors.white60),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.male, size: 11, color: Colors.blue.shade300),
                const SizedBox(width: 2),
                const Text(
                  '23岁',
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _buildDarkCard(Icons.history_rounded, '浏览记录', '看过的笔记'),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildDarkCard(
                  Icons.account_balance_wallet_rounded,
                  '钱包',
                  '查看详情',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // 数字和文字拆开排版，更整齐细腻
  Widget _buildStatItem(String count, String label) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(
          count,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.white60),
        ),
      ],
    );
  }

  Widget _buildDarkCard(IconData icon, String title, String subtitle) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      // 调小内边距
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.04), // 极具呼吸感的超低透明度
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: Colors.white70),
              const SizedBox(width: 6),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 10, color: Colors.white38),
          ),
        ],
      ),
    );
  }

  @override
  double get maxExtent => maxHeight;

  @override
  double get minExtent => minHeight;

  @override
  bool shouldRebuild(covariant _ProfileHeaderDelegate oldDelegate) {
    return maxHeight != oldDelegate.maxHeight ||
        minHeight != oldDelegate.minHeight;
  }
}

class _StickyTabBarDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;

  _StickyTabBarDelegate({required this.child});

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return SizedBox(height: maxExtent, child: child);
  }

  @override
  double get maxExtent => 50.0; // 高度微微调低，更紧凑

  @override
  double get minExtent => 50.0;

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) =>
      false;
}

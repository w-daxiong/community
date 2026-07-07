import 'package:flutter/material.dart';
import 'package:get/get.dart';

// 注意这里的相对路径，向上跳5层回到lib，进入components
import '../../../../../components/global_cached_image.dart';
import '../../../../../components/global_image_viewer.dart';
import '../../../../../components/inline_video_player.dart';

class PostCardWidget extends StatelessWidget {
  final Map<String, dynamic> post;

  const PostCardWidget({super.key, required this.post});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          const SizedBox(height: 12),
          Text(
            post['content'],
            style: const TextStyle(
              fontSize: 15,
              color: Color(0xFF333333),
              height: 1.5,
            ),
          ),
          const SizedBox(height: 10),
          _buildMediaSection(),
          const SizedBox(height: 16),
          _buildFooter(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    // 🌟 1. 安全解析后端字段：如果是 null，就默认给 false，绝对不会再崩溃！
    bool isSelf = post['isSelf'] == true;
    bool hasFollowed = post['hasFollowed'] == true;
    bool isVerified = post['isVerified'] == true;

    return Row(
      children: [
        CircleAvatar(backgroundImage: NetworkImage(post['avatar']), radius: 20),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    post['author'],
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(width: 4),
                  // 🌟 2. 只有明确为 true 时才显示黄V认证
                  if (isVerified)
                    const Icon(Icons.verified, color: Colors.blue, size: 14),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                post['timeInfo'],
                style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
              ),
            ],
          ),
        ),

        // 🌟 3. 核心业务逻辑：如果是自己的帖子，显示三个点；如果是别人的帖子，显示关注按钮
        isSelf
            ? Icon(Icons.more_horiz, color: Colors.grey.shade400)
            : GestureDetector(
                onTap: () {
                  // TODO: 这里以后用来调用关注/取消关注接口
                  print("点击了关注按钮");
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    // 🌟 4. 如果已经关注了，边框变成灰色；没关注就是主题粉色
                    border: Border.all(
                      color: hasFollowed
                          ? Colors.grey.shade300
                          : const Color(0xFFF96E8E),
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    hasFollowed ? '已关注' : '+ 关注',
                    style: TextStyle(
                      color: hasFollowed
                          ? Colors.grey.shade500
                          : const Color(0xFFF96E8E),
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
      ],
    );
  }

  Widget _buildMediaSection() {
    if (post['type'] == 'video') {
      return InlineVideoPlayer(
        videoUrl: post['videoUrl'] ?? 'https://vjs.zencdn.net/v/oceans.mp4',
        coverUrl: post['cover'] ?? '',
        duration: post['videoDuration'] ?? '00:00',
        views: post['videoViews']?.toString() ?? '0',
      );
    }

    List<String> images = post['images'] == null
        ? []
        : List<String>.from(post['images']);
    if (images.length == 1) {
      return GestureDetector(
        onTap: () => Get.to(
          () => GlobalImageViewer(images: images, initialIndex: 0),
          transition: Transition.fadeIn,
        ),
        child: GlobalCachedImage(
          imageUrl: images[0],
          width: double.infinity,
          height: 200,
          fit: BoxFit.cover,
          borderRadius: 12,
        ),
      );
    } else if (images.length == 2) {
      return Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => Get.to(
                () => GlobalImageViewer(images: images, initialIndex: 0),
                transition: Transition.fadeIn,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: GlobalCachedImage(
                  imageUrl: images[0],
                  height: 160,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: GestureDetector(
              onTap: () => Get.to(
                () => GlobalImageViewer(images: images, initialIndex: 1),
                transition: Transition.fadeIn,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: GlobalCachedImage(
                  imageUrl: images[1],
                  height: 160,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
        ],
      );
    } else {
      return _ImageCarouselWidget(images: images);
    }
  }

  Widget _buildFooter() {
    // 🌟 同样安全解析点赞和收藏字段
    bool hasLiked = post['hasLiked'] == true;
    bool hasCollected = post['hasCollected'] == true;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // 🌟 真实的“点赞”图标和颜色逻辑
        _buildIconText(
          hasLiked ? Icons.favorite : Icons.favorite_border, // 点过赞就变成实心红心
          post['likes'].toString(),
          color: hasLiked ? const Color(0xFFF96E8E) : Colors.grey.shade600,
        ),
        _buildIconText(Icons.chat_bubble_outline, post['comments'].toString()),
        _buildIconText(Icons.reply_outlined, post['shares'].toString()),

        // 🌟 真实的“收藏”图标逻辑
        Icon(
          hasCollected ? Icons.bookmark : Icons.bookmark_border,
          color: hasCollected ? const Color(0xFFA862EA) : Colors.grey.shade500,
          size: 22,
        ),
      ],
    );
  }

  Widget _buildIconText(IconData icon, String text, {Color? color}) {
    return Row(
      children: [
        Icon(icon, size: 20, color: color ?? Colors.grey.shade600),
        const SizedBox(width: 4),
        Text(
          text,
          style: TextStyle(color: color ?? Colors.grey.shade600, fontSize: 13),
        ),
      ],
    );
  }
}

// 轮播图组件
class _ImageCarouselWidget extends StatefulWidget {
  final List<String> images;

  const _ImageCarouselWidget({required this.images});

  @override
  State<_ImageCarouselWidget> createState() => _ImageCarouselWidgetState();
}

class _ImageCarouselWidgetState extends State<_ImageCarouselWidget> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 220,
          child: PageView.builder(
            itemCount: widget.images.length,
            onPageChanged: (index) => setState(() => _currentIndex = index),
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: GestureDetector(
                  onTap: () => Get.to(
                    () => GlobalImageViewer(
                      images: widget.images,
                      initialIndex: index,
                    ),
                    transition: Transition.fadeIn,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: GlobalCachedImage(
                      imageUrl: widget.images[index],
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(widget.images.length, (index) {
            bool isActive = _currentIndex == index;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              height: 6,
              width: isActive ? 16 : 6,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(3),
                gradient: isActive
                    ? const LinearGradient(
                        colors: [Color(0xFFF96E8E), Color(0xFFA862EA)],
                      )
                    : null,
                color: isActive ? null : Colors.grey.shade300,
              ),
            );
          }),
        ),
      ],
    );
  }
}

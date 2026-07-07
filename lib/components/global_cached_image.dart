import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

class GlobalCachedImage extends StatelessWidget {
  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final double borderRadius;

  const GlobalCachedImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover, // 默认裁剪方式为 cover，最适合信息流
    this.borderRadius = 0.0
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: CachedNetworkImage(
          imageUrl: imageUrl,
          width: width,
          height: height,
          fit: fit,
          // 1. 加载中的过渡动画（大厂标准的浅灰色骨架背景）
          placeholder: (context, url) =>
              Container(
                width: width,
                height: height,
                color: const Color(0xFFF0F0F0), // 极浅的灰色，视觉上很高级
              ),
          // 2. 加载失败时的占位图（比如断网了）
          errorWidget: (context, url, error) =>
              Container(
                width: width,
                height: height,
                color: const Color(0xFFF0F0F0),
                child: const Center(
                  child: Icon(
                      Icons.broken_image_rounded, color: Colors.grey, size: 24),
                ),
              ),
          // 3. 淡入动画时长（图片加载出来时丝滑渐显）
          fadeInDuration: const Duration(milliseconds: 300),
        ),
    );
  }
}
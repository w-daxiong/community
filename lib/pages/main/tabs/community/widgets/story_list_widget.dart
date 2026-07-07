import 'package:flutter/material.dart';
import '../community_mock_data.dart';

class StoryListWidget extends StatelessWidget {
  const StoryListWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 16),
      height: 125, // 保持足够的高度防溢出
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          // 固定的“我的故事”按钮
          _buildStoryItem('我的故事', null, isAdd: true),
          // 循环渲染假数据
          ...MockData.stories.map((story) => _buildStoryItem(story['name']!, story['avatar']!)),
        ],
      ),
    );
  }

  Widget _buildStoryItem(String name, String? avatarUrl, {bool isAdd = false}) {
    return Padding(
      padding: const EdgeInsets.only(right: 20),
      child: Column(
        children: [
          Stack(
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: isAdd ? null : const LinearGradient(colors: [Color(0xFFF96E8E), Color(0xFFA862EA)]),
                  border: isAdd ? Border.all(color: Colors.grey.shade300, width: 2, style: BorderStyle.solid) : null,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(2.0),
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                      image: avatarUrl != null ? DecorationImage(image: NetworkImage(avatarUrl), fit: BoxFit.cover) : null,
                    ),
                    child: isAdd ? const Icon(Icons.person, color: Colors.grey, size: 30) : null,
                  ),
                ),
              ),
              if (isAdd)
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFFA862EA)),
                    child: const Icon(Icons.add, color: Colors.white, size: 16),
                  ),
                )
            ],
          ),
          const SizedBox(height: 8),
          Text(name, style: TextStyle(fontSize: 12, color: Colors.grey.shade800)),
        ],
      ),
    );
  }
}
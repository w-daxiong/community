import 'package:flutter/material.dart';
import '../community_mock_data.dart';

class TopicListWidget extends StatelessWidget {
  const TopicListWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.only(top: 16, bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('热门话题', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1A1A1A))),
                Text('全部 >', style: TextStyle(fontSize: 13, color: Colors.grey.shade500)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 32,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: MockData.topics.map((topic) {
                bool isHot = topic['isHot'];
                return Container(
                  margin: const EdgeInsets.only(right: 12),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: isHot ? const Color(0xFFFFF0F3) : const Color(0xFFF6F7F8),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      if (isHot) const Icon(Icons.local_fire_department, color: Color(0xFFFF4D4F), size: 14),
                      if (isHot) const SizedBox(width: 4),
                      Text(
                        topic['title'],
                        style: TextStyle(fontSize: 13, color: isHot ? const Color(0xFFFF4D4F) : Colors.grey.shade700, fontWeight: isHot ? FontWeight.bold : FontWeight.normal),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          )
        ],
      ),
    );
  }
}
class MockData {
  // 1. 顶部故事头像数据 (已替换为极其稳定的文字头像 API)
  static final List<Map<String, String>> stories = [
    {
      'name': '小明',
      'avatar':
          'https://ui-avatars.com/api/?name=明&background=FF6B6B&color=fff&size=150',
    },
    {
      'name': '小雅',
      'avatar':
          'https://ui-avatars.com/api/?name=雅&background=A862EA&color=fff&size=150',
    },
    {
      'name': '阿杰',
      'avatar':
          'https://ui-avatars.com/api/?name=杰&background=6366F1&color=fff&size=150',
    },
    {
      'name': 'Lisa',
      'avatar':
          'https://ui-avatars.com/api/?name=L&background=F96E8E&color=fff&size=150',
    },
    {
      'name': '大山',
      'avatar':
          'https://ui-avatars.com/api/?name=山&background=22C55E&color=fff&size=150',
    },
  ];

  static final List<Map<String, dynamic>> topics = [
    {'title': '#美食探店', 'isHot': true},
    {'title': '#旅行日记', 'isHot': false},
    {'title': '#摄影分享', 'isHot': false},
    {'title': '#日常打卡', 'isHot': false},
  ];

  static final List<Map<String, dynamic>> posts = [
    // 场景1：视频格式
    {
      'type': 'video',
      'author': '光影阿杰',
      'avatar':
          'https://ui-avatars.com/api/?name=杰&background=6366F1&color=fff&size=150',
      'isVerified': true,
      'timeInfo': '昨天 · 北京',
      'content':
          '用镜头记录城市的黄昏时刻 🌇 每一帧都是壁纸级别的画面！这次尝试了新的调色风格，大家觉得怎么样？ #摄影分享 #城市风光',
      'cover':
          'https://images.unsplash.com/photo-1477959858617-67f85cf4f1df?w=800&q=80',
      'videoViews': '5.6w',
      'videoDuration': '02:34',
      'likes': '3.5k',
      'comments': '234',
      'shares': '89',
    },
    // 场景3：双图并排格式
    {
      'type': 'image',
      'author': '喵星人的日常',
      'avatar':
          'https://ui-avatars.com/api/?name=喵&background=F96E8E&color=fff&size=150',
      'isVerified': false,
      'timeInfo': '1天前 · 成都',
      'content': '我家主子今天终于肯让我抱了！！！感动天感动地😭 平时高冷得要命，今天居然主动蹭我，还呼噜呼噜的～ #宠物日常 #猫咪',
      'images': [
        'https://images.unsplash.com/photo-1514888286974-6c03e2ca1dba?w=500&q=80',
        'https://images.unsplash.com/photo-1573865526739-10659fec78a5?w=500&q=80',
      ],
      'likes': '5.2k',
      'comments': '342',
      'shares': '156',
    },
    // 场景2：多图轮播格式
    {
      'type': 'image',
      'author': '美食探店达人',
      'avatar':
          'https://ui-avatars.com/api/?name=达人&background=FF6B6B&color=fff&size=150',
      'isVerified': true,
      'timeInfo': '2小时前 · 上海',
      'content': '发现一家超宝藏的日式拉面店！🍜 汤底浓郁到让人想舔碗，叉烧入口即化，溏心蛋更是绝了！#美食探店 #日式料理',
      'images': [
        'https://images.unsplash.com/photo-1557872943-16a5ac26437e?w=800&q=80',
        'https://images.unsplash.com/photo-1569718212165-3a8278d5f624?w=800&q=80',
        'https://images.unsplash.com/photo-1617093727343-374698b1b08d?w=800&q=80',
        'https://images.unsplash.com/photo-1552611052-33e04de081de?w=800&q=80',
      ],
      'likes': '1.2k',
      'comments': '86',
      'shares': '32',
    },
    {
      'type': 'image',
      'author': '喵星人的日常',
      'avatar':
          'https://ui-avatars.com/api/?name=喵&background=F96E8E&color=fff&size=150',
      'isVerified': false,
      'timeInfo': '1天前 · 成都',
      'content': '我家主子今天终于肯让我抱了！！！感动天感动地😭 平时高冷得要命，今天居然主动蹭我，还呼噜呼噜的～ #宠物日常 #猫咪',
      'images': [
        'https://images.unsplash.com/photo-1514888286974-6c03e2ca1dba?w=500&q=80',
      ],
      'likes': '5.2k',
      'comments': '342',
      'shares': '156',
    },
  ];
}

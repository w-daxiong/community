import 'package:get/get.dart';
import '../utils/sp_util.dart'; // 引入咱们刚刚写的本地存储工具

class UserStore extends GetxController {
  // 1. 定义响应式变量（后面加 .obs 就代表它是响应式的，值一变，UI 自动变）
  var token = ''.obs;
  var nickname = ''.obs;
  var avatar = ''.obs;
  var userId = 0.obs;
  var shelinNo = ''.obs; // 社邻号是字符串
  var followingCount = 0.obs; // 关注数
  var followerCount = 0.obs; // 粉丝数
  var likeCollectCount = 0.obs; // 获赞与收藏数

  // 快捷判断是否登录的计算属性
  bool get isLogin => token.value.isNotEmpty;

  // 2. 初始化方法（App 刚启动时，从“硬盘”把数据读到“内存”里）
  @override
  void onInit() {
    super.onInit();
    token.value = SpUtil.getString('token');
    nickname.value = SpUtil.getString('nickname');
    avatar.value = SpUtil.getString('avatar');
    userId.value = SpUtil.getInt('userId');
    shelinNo.value = SpUtil.getString('shelinNo');
    followingCount.value = SpUtil.getInt('followingCount');
    followerCount.value = SpUtil.getInt('followerCount');
    likeCollectCount.value = SpUtil.getInt('likeCollectCount');
  }

  // 3. 登录成功后的处理（同时存入“硬盘”和“内存”）
  void saveLoginInfo(Map<String, dynamic> userData) async {
    // 存入硬盘 (持久化)
    await SpUtil.setString('token', userData['token']);
    await SpUtil.setString('nickname', userData['nickname']);
    await SpUtil.setString('avatar', userData['avatar']);
    await SpUtil.setInt('userId', userData['id'] ?? 0);
    await SpUtil.setString('shelinNo', userData['shelinNo'] ?? '');
    await SpUtil.setInt('followingCount', userData['followingCount'] ?? 0);
    await SpUtil.setInt('followerCount', userData['followerCount'] ?? 0);
    await SpUtil.setInt('likeCollectCount', userData['likeCollectCount'] ?? 0);

    // 存入内存 (触发 UI 刷新)
    token.value = userData['token'];
    nickname.value = userData['nickname'];
    avatar.value = userData['avatar'];
    userId.value = userData['id'] ?? 0;
    shelinNo.value = userData['shelinNo'] ?? '';
    followingCount.value = userData['followingCount'] ?? 0;
    followerCount.value = userData['followerCount'] ?? 0;
    likeCollectCount.value = userData['likeCollectCount'] ?? 0;
  }

  // 4. 退出登录的处理（同时清空“硬盘”和“内存”）
  void logout() async {
    // 清空硬盘
    await SpUtil.remove('token');
    await SpUtil.remove('nickname');
    await SpUtil.remove('avatar');
    await SpUtil.remove('userId');
    await SpUtil.remove('shelinNo');
    await SpUtil.remove('followingCount');
    await SpUtil.remove('followerCount');
    await SpUtil.remove('likeCollectCount');

    // 清空内存
    token.value = '';
    nickname.value = '';
    avatar.value = '';
    userId.value = 0;
    shelinNo.value = '';
    followingCount.value = 0;
    followerCount.value = 0;
    likeCollectCount.value = 0;

    // 跳回登录页
    Get.offAllNamed('/login'); // 假设你的登录页路由是 /login
  }
}
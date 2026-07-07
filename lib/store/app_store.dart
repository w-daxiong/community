import 'package:get/get.dart';

class AppStore extends GetxController {
  // 本次冷启动是否已经显示过闪屏页（存在内存中，杀掉 App 后台才会重置为 false）
  var hasShownSplashThisSession = false.obs;

  // 闪屏页 3 秒倒计时结束后调用这个方法
  void setSplashShown() {
    hasShownSplashThisSession.value = true;
  }
}
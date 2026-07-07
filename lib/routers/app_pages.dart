import 'package:get/get.dart';

import '../pages/main/main_binding.dart';
import 'app_routes.dart';
// 导入你的页面
import '../pages/splash/splash_page.dart';
import '../pages/auth/auth_screen.dart';
import '../pages/main/main_page.dart';

class AppPages {
  static final pages = [
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashPage(),
        binding: MainBinding()
    ),
    GetPage(
      name: AppRoutes.auth,
      page: () => const AuthScreen(),
      // binding: SettingsBinding(),
    ),
    GetPage(
      name: AppRoutes.main,
      page: () => const MainPage(),
      // binding: ProfileBinding(),
    ),
  ];
}

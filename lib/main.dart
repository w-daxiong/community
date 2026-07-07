import 'package:bot_toast/bot_toast.dart';
import 'package:community/routers/app_pages.dart';
import 'package:community/routers/app_routes.dart';
import 'package:community/store/app_store.dart';
import 'package:community/store/user_store.dart';
import 'package:community/theme/app_theme.dart';
import 'package:community/utils/sp_util.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get/get_navigation/src/root/get_material_app.dart';

void main() async{
  WidgetsFlutterBinding.ensureInitialized();
  await SpUtil.init(); //初始化本地存储
  Get.put(AppStore());
  Get.put(UserStore()); //初始化全局 Store (内存)，Get.put 会立刻执行 UserStore 里面的 onInit 方法
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  String _getInitialRoute() {
    final appStore = Get.find<AppStore>();
    final userStore = Get.find<UserStore>();

    // 1. 只要是冷启动（也就是没看过闪屏），强制去闪屏页！
    if (!appStore.hasShownSplashThisSession.value) {
      return AppRoutes.splash;
    }

    // 2. 如果已经看过闪屏页了（比如热启动），看有没有登录
    return userStore.isLogin ? AppRoutes.main : AppRoutes.auth;
  }
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      builder: BotToastInit(), //初始化 BotToast
      navigatorObservers: [BotToastNavigatorObserver()], //注册 BotToast 的路由观察者
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,  // Material 组件的本地化（就是把 Copy 变成 复制 的关键）
        GlobalWidgetsLocalizations.delegate,   // Widget 组件的本地化（文字方向等）
        GlobalCupertinoLocalizations.delegate, // Cupertino (iOS风格) 组件的本地化
      ],
      debugShowCheckedModeBanner: false,
      supportedLocales: const [
        Locale('zh', 'CH'), // 设置支持中文简体  加上上面是为了修改 输入框长按菜单为中文
      ],
      title: '社邻',
      theme: AppTheme.theme,
      initialRoute: _getInitialRoute(),
      getPages: AppPages.pages,
    );
  }
}
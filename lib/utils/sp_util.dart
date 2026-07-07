import 'package:shared_preferences/shared_preferences.dart';

class SpUtil {
  static SharedPreferences? _prefs;

  // 【核心】App 启动时，先初始化这个工具
  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // 存字符串 (比如存 Token、昵称、头像)
  static Future<bool> setString(String key, String value) async {
    return await _prefs?.setString(key, value) ?? false;
  }

  // 取字符串
  static String getString(String key) {
    return _prefs?.getString(key) ?? '';
  }

  // 存数字 (以后可能用来存用户 ID 等)
  static Future<bool> setInt(String key, int value) async {
    return await _prefs?.setInt(key, value) ?? false;
  }

  static int getInt(String key) {
    return _prefs?.getInt(key) ?? 0;
  }

  // 退出登录时清除某一项数据
  static Future<bool> remove(String key) async {
    return await _prefs?.remove(key) ?? false;
  }

  // 清空所有本地存储
  static Future<bool> clear() async {
    return await _prefs?.clear() ?? false;
  }
}
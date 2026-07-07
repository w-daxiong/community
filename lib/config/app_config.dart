class AppConfig {
  /// 全局视频本地缓存的有效天数
  /// 超过这个天数没有观看的视频，会被系统自动清理以释放手机内存
  static const int videoCacheDays = 30;
  static const String baseUrl = 'http://192.168.1.34:8080'; //请求地址
}
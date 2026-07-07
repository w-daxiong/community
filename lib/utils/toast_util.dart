import 'package:bot_toast/bot_toast.dart';
import 'package:flutter/material.dart';

class ToastUtil {
  /// 普通文字提示（默认居中）
  static void show(String text) {
    BotToast.showText(
      text: text,
      align: const Alignment(0, 0), // 在这里写死居中，以后全局生效！
      contentColor: const Color(0xCC000000), // 你还可以在这里统一修改背景色、字体大小等
      borderRadius: const BorderRadius.all(Radius.circular(8)),
    );
  }

  /// 显示 Loading 遮罩
  static void showLoading() {
    BotToast.showLoading();
  }

  /// 关闭 Loading
  static void hideLoading() {
    BotToast.closeAllLoading();
  }
}
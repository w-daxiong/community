import 'package:get/get.dart';

class MainController extends GetxController {
  var currentIndex = 0.obs;
  DateTime? lastPopTime;

  void changeTab(int index) {
    currentIndex.value = index;
  }
}
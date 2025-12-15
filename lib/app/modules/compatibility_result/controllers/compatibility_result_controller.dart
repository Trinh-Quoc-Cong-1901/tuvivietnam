import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CompatibilityResultController extends GetxController {
  RxInt selectedTab = 0.obs;
  final scrollController = ScrollController();

  void changeTab(int index) {
    selectedTab.value = index;
  }

  void overviewCompatibility() {
    Get.toNamed('/compatibility-overview');
  }

  void scrollToTop() {
    scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeInOut,
    );
  }

  @override
  void onClose() {
    scrollController.dispose();
    super.onClose();
  }
}

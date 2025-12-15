import 'package:get/get.dart';
import 'package:flutter/material.dart';

class CompatibilityCardController extends GetxController {
  var selectedTab = 0.obs;
  final TransformationController transformController =
      TransformationController();

  void selectMyChart() => selectedTab.value = 0;
  void selectPartnerChart() => selectedTab.value = 1;

  @override
  void onClose() {
    transformController.dispose();
    super.onClose();
  }
}

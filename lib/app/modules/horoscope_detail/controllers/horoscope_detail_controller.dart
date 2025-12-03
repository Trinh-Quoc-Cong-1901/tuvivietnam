import 'package:flutter/material.dart';
import 'package:get/get.dart';

class HoroscopeDetailController extends GetxController {
  // Observable properties
  final RxString name = ''.obs;
  final RxString gender = ''.obs;
  final RxString birthPlace = ''.obs;
  final RxString cungMenh = ''.obs;
  final RxString cungThan = ''.obs;
  final RxBool isDownloading = false.obs;

  // Original form data
  final Rx<Map<String, dynamic>> horoscopeData = Rx<Map<String, dynamic>>({});

  @override
  void onInit() {
    super.onInit();

    // Get arguments passed from result view
    final args = Get.arguments;
    if (args != null && args is Map<String, dynamic>) {
      name.value = args['name'] ?? '';
      gender.value = args['gender'] ?? '';
      birthPlace.value = args['birthPlace'] ?? '';
      cungMenh.value = args['cungMenh'] ?? '';
      cungThan.value = args['cungThan'] ?? '';
      horoscopeData.value = args['horoscopeData'] ?? {};
    }
  }

  /// Handle download action
  void handleDownload() async {
    if (isDownloading.value) return;

    isDownloading.value = true;

    try {
      // Simulate download process
      await Future.delayed(const Duration(seconds: 2));

      // Show success message
      Get.snackbar(
        'Thành công',
        'Đã lưu lá số vào thư viện ảnh',
        backgroundColor: Colors.green,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
    } catch (e) {
      // Show error message
      Get.snackbar(
        'Lỗi',
        'Không thể tải lá số. Vui lòng thử lại.',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
    } finally {
      isDownloading.value = false;
    }
  }

  /// Navigate back to result view
  void navigateBackToResult() {
    Get.back();
  }

  /// Navigate to palace detail view for interpretation
  void navigateToInterpretation() {
    final args = Get.arguments;
    Get.toNamed('/horoscope-palace-detail', arguments: {
      'source': 'detail',
      'palaceName': 'Tổng quan',
      'horoscopeData': horoscopeData.value,
      'name': args?['name'] ?? name.value,
      'birthDate': args?['birthDate'],
      'birthHour': args?['birthHour'],
      'gender': args?['gender'] ?? gender.value,
      'birthPlace': args?['birthPlace'] ?? birthPlace.value,
      'viewYear': args?['viewYear'],
    });
  }
}
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../routes/app_pages.dart';

class HoroscopeResultController extends GetxController {
  // Observable properties
  final RxString name = ''.obs;
  final RxString gender = ''.obs;
  final Rx<DateTime> birthDate = DateTime.now().obs;
  final RxString birthHour = ''.obs;
  final RxString birthPlace = ''.obs;
  final RxString cungMenh = 'Thiên Lương'.obs; // Default fallback
  final RxString cungThan = 'Mệnh'.obs; // Default fallback

  // Original form data
  final Rx<Map<String, dynamic>> horoscopeData = Rx<Map<String, dynamic>>({});

  @override
  void onInit() {
    super.onInit();

    // Get arguments passed from confirmation dialog
    final args = Get.arguments;
    if (args != null && args is Map<String, dynamic>) {
      name.value = args['name'] ?? '';
      gender.value = args['gender'] ?? '';
      birthDate.value = args['birthDate'] ?? DateTime.now();
      birthHour.value = args['birthHour'] ?? '';
      birthPlace.value = args['birthPlace'] ?? '';
      horoscopeData.value = args['horoscopeData'] ?? {};

      // Parse cung mệnh và cung thân từ dữ liệu
      _parseCungMenhAndCungThan();
    }
  }

  /// Parse cung mệnh và cung thân từ dữ liệu (simplified version)
  void _parseCungMenhAndCungThan() {
    // For now, use default values
    // In a real app, this would parse from actual horoscope API data
    cungMenh.value = 'Thiên Lương';
    cungThan.value = 'Mệnh';

    // TODO: Implement actual parsing logic when horoscope API is integrated
    // This would be similar to la_so_summary_controller.dart logic
  }

  /// Navigate to horoscope detail view
  void navigateToDetail() {
    Get.toNamed(
      Routes.HOROSCOPE_DETAIL,
      arguments: {
        'name': name.value,
        'gender': gender.value,
        'birthDate': birthDate.value,
        'birthHour': birthHour.value,
        'birthPlace': birthPlace.value,
        'cungMenh': cungMenh.value,
        'cungThan': cungThan.value,
        'horoscopeData': horoscopeData.value,
      },
    );
  }

  /// Format date for display
  String formatDate(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date);
  }

  /// Get icon for gender
  IconData getGenderIcon(String gender) {
    return gender.toLowerCase() == 'nữ'
        ? Icons.female_outlined
        : Icons.male_outlined;
  }
}
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../routes/app_pages.dart';
import '../../../core/services/horoscope_storage_service.dart';
import '../../horoscope/controllers/horoscope_controller.dart';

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
      _parseCungMenhAndCungThan().then((_) {
        print('✅ Initialization completed');
      }).catchError((e) {
        print('❌ Error during initialization: $e');
      });

      print('📊 HoroscopeResult initialized with: ${name.value}');
    }
  }

  /// Parse cung mệnh và cung thân từ dữ liệu
  Future<void> _parseCungMenhAndCungThan() async {
    try {
      // Try to parse from saved horoscope data if available
      final data = horoscopeData.value;

      if (data.isNotEmpty) {
        // Parse cung mệnh và cung thân from data
        // This is a basic implementation - in real app would use API data
        cungMenh.value = _extractCungMenh(data);
        cungThan.value = _extractCungThan(data);
      } else {
        // Use default values based on basic calculation
        _setDefaultValues();
      }

      print('📊 Parsed - Cung Mệnh: ${cungMenh.value}, Cung Thân: ${cungThan.value}');

      // Update storage with parsed values
      await _updateStorageWithParsedData();
    } catch (e) {
      print('❌ Error parsing horoscope data: $e');
      _setDefaultValues();
    }
  }

  /// Update storage with parsed cung mệnh and cung thân
  Future<void> _updateStorageWithParsedData() async {
    try {
      final args = Get.arguments;
      if (args != null && args is Map<String, dynamic> && args.containsKey('horoscopeItem')) {
        final horoscopeItemData = args['horoscopeItem'] as Map<String, dynamic>;
        final itemId = horoscopeItemData['id'] as String;

        final storageService = HoroscopeStorageService.instance;
        final existingItem = await storageService.getHoroscopeItem(itemId);

        if (existingItem != null) {
          final updatedItem = existingItem.copyWith(
            cungMenh: cungMenh.value,
            cungThan: cungThan.value,
          );

          await storageService.updateHoroscopeItem(itemId, updatedItem);

          // Refresh horoscope controller data if it exists
          if (Get.isRegistered<HoroscopeController>()) {
            final horoscopeController = Get.find<HoroscopeController>();
            await horoscopeController.refreshData();
          }

          print('✅ Updated storage with parsed values');
        }
      }
    } catch (e) {
      print('⚠️ Could not update storage with parsed values: $e');
    }
  }

  /// Extract cung mệnh from horoscope data
  String _extractCungMenh(Map<String, dynamic> data) {
    // Basic implementation - would be replaced with proper API parsing
    final birthYear = birthDate.value.year;
    final remainder = birthYear % 12;

    final cungMenhList = [
      'Thiên Phủ', 'Liêm Trinh', 'Thiên Đồng', 'Vũ Khúc',
      'Thái Dương', 'Thiên Cơ', 'Tía Vi', 'Thái Âm',
      'Tham Lang', 'Cự Môn', 'Thiên Tướng', 'Thiên Lương'
    ];

    return cungMenhList[remainder];
  }

  /// Extract cung thân from horoscope data
  String _extractCungThan(Map<String, dynamic> data) {
    // Basic implementation based on birth hour
    final hourMapping = {
      'Tý': 'Mệnh',
      'Sửu': 'Phụ Mẫu',
      'Dần': 'Phúc Đức',
      'Mão': 'Điền Trạch',
      'Thìn': 'Quan Lộc',
      'Tỵ': 'Nô Bộc',
      'Ngọ': 'Thiên Di',
      'Mùi': 'Tật Ách',
      'Thân': 'Tài Bạch',
      'Dậu': 'Tử Tức',
      'Tuất': 'Phụ Thể',
      'Hợi': 'Huynh Đệ',
    };

    // Extract hour from birth hour string
    for (String hour in hourMapping.keys) {
      if (birthHour.value.contains(hour)) {
        return hourMapping[hour] ?? 'Mệnh';
      }
    }

    return 'Mệnh'; // Default
  }

  /// Set default values when parsing fails
  void _setDefaultValues() {
    cungMenh.value = 'Thiên Phủ';
    cungThan.value = 'Mệnh';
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
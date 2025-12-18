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

  /// Extract cung mệnh from horoscope data (using logic from lich-am app)
  String _extractCungMenh(Map<String, dynamic> data) {
    try {
      print('🔍 Debug - Full horoscope data: $data');

      if (data.isEmpty) {
        print('❌ Debug - Data is empty');
        return 'Chưa xác định';
      }

      // Check different possible API response structures
      Map<String, dynamic>? apiData;

      // Try different paths to find the actual palace data
      if (data.containsKey('data')) {
        apiData = data['data'];
        print('🔍 Debug - Found data key: $apiData');
      } else if (data.containsKey('result')) {
        apiData = data['result'];
        print('🔍 Debug - Found result key: $apiData');
      } else if (data.containsKey('response')) {
        apiData = data['response'];
        print('🔍 Debug - Found response key: $apiData');
      } else {
        apiData = data; // Use the data directly
        print('🔍 Debug - Using data directly');
      }

      if (apiData == null) {
        print('❌ Debug - No API data found');
        return 'Chưa xác định';
      }

      // Look for palace data in different possible locations
      Map<String, dynamic>? palaces;

      if (apiData.containsKey('laso_details') &&
          apiData['laso_details'] is Map<String, dynamic>) {
        final lasoDetails = apiData['laso_details'] as Map<String, dynamic>;
        if (lasoDetails.containsKey('palaces')) {
          palaces = lasoDetails['palaces'] as Map<String, dynamic>?;
        }
      } else if (apiData.containsKey('palaces')) {
        palaces = apiData['palaces'] as Map<String, dynamic>?;
      } else if (apiData.containsKey('cung_data')) {
        palaces = apiData['cung_data'] as Map<String, dynamic>?;
      }

      if (palaces == null) {
        print('❌ Debug - No palaces data found. API data keys: ${apiData.keys}');
        return 'Chưa xác định';
      }

      print('🔍 Debug - Found palaces: ${palaces.keys}');

      // Find palace with MỆNH function
      for (String key in palaces.keys) {
        try {
          final palaceInfo = palaces[key];
          if (palaceInfo is! Map<String, dynamic>) continue;

          print('🔍 Debug - Checking palace $key: ${palaceInfo.keys}');

          // Check different possible field names for palace function
          String cungChucNang = '';
          if (palaceInfo.containsKey('cung_chuc_nang')) {
            cungChucNang = palaceInfo['cung_chuc_nang']?.toString() ?? '';
          } else if (palaceInfo.containsKey('function')) {
            cungChucNang = palaceInfo['function']?.toString() ?? '';
          } else if (palaceInfo.containsKey('palace_function')) {
            cungChucNang = palaceInfo['palace_function']?.toString() ?? '';
          } else if (palaceInfo.containsKey('name')) {
            cungChucNang = palaceInfo['name']?.toString() ?? '';
          }

          print('🔍 Debug - Palace $key function: $cungChucNang');

          if (cungChucNang.contains('MỆNH') || cungChucNang.contains('Mệnh')) {
            print('✅ Debug - Found MỆNH palace: $key');

            // Check different possible field names for main star
            dynamic chinhTinh;
            if (palaceInfo.containsKey('chinh_tinh')) {
              chinhTinh = palaceInfo['chinh_tinh'];
            } else if (palaceInfo.containsKey('main_stars')) {
              chinhTinh = palaceInfo['main_stars'];
            } else if (palaceInfo.containsKey('stars')) {
              chinhTinh = palaceInfo['stars'];
            } else if (palaceInfo.containsKey('primary_stars')) {
              chinhTinh = palaceInfo['primary_stars'];
            }

            if (chinhTinh is List && chinhTinh.isNotEmpty) {
              final mainStar = chinhTinh[0];
              print('🔍 Debug - Main star data: $mainStar');

              if (mainStar is Map<String, dynamic>) {
                final starName = mainStar['name']?.toString() ?? mainStar['ten']?.toString() ?? '';
                final bright = mainStar['bright']?.toString() ?? mainStar['do_sang']?.toString() ?? '';

                if (starName.isNotEmpty) {
                  final result = bright.isNotEmpty ? '$starName ($bright)' : starName;
                  print('✅ Debug - Found Cung Mệnh: $result');
                  return result;
                }
              }
            }
            // If no main star found, return "Vô chính diệu"
            print('⚠️ Debug - MỆNH palace found but no main star');
            return 'Vô chính diệu';
          }
        } catch (e) {
          print('❌ Debug - Error checking palace $key: $e');
          continue;
        }
      }

      print('❌ Debug - No MỆNH palace found');
      return 'Chưa xác định';
    } catch (e) {
      print('❌ Debug - Exception in _extractCungMenh: $e');
      return 'Chưa xác định';
    }
  }

  /// Extract cung thân from horoscope data (using logic from lich-am app)
  String _extractCungThan(Map<String, dynamic> data) {
    try {
      print('🔍 Debug Thân - Processing data...');

      if (data.isEmpty) {
        print('❌ Debug Thân - Data is empty');
        return 'Chưa xác định';
      }

      // Check different possible API response structures (same as cung mệnh)
      Map<String, dynamic>? apiData;

      if (data.containsKey('data')) {
        apiData = data['data'];
      } else if (data.containsKey('result')) {
        apiData = data['result'];
      } else if (data.containsKey('response')) {
        apiData = data['response'];
      } else {
        apiData = data;
      }

      if (apiData == null) {
        print('❌ Debug Thân - No API data found');
        return 'Chưa xác định';
      }

      // Look for palace data in different possible locations
      Map<String, dynamic>? palaces;

      if (apiData.containsKey('laso_details') &&
          apiData['laso_details'] is Map<String, dynamic>) {
        final lasoDetails = apiData['laso_details'] as Map<String, dynamic>;
        if (lasoDetails.containsKey('palaces')) {
          palaces = lasoDetails['palaces'] as Map<String, dynamic>?;
        }
      } else if (apiData.containsKey('palaces')) {
        palaces = apiData['palaces'] as Map<String, dynamic>?;
      } else if (apiData.containsKey('cung_data')) {
        palaces = apiData['cung_data'] as Map<String, dynamic>?;
      }

      if (palaces == null) {
        print('❌ Debug Thân - No palaces data found');
        return 'Chưa xác định';
      }

      // Find palace with (THÂN) indicator
      for (String key in palaces.keys) {
        try {
          final palaceInfo = palaces[key];
          if (palaceInfo is! Map<String, dynamic>) continue;

          // Check different possible field names for palace function
          String cungChucNang = '';
          if (palaceInfo.containsKey('cung_chuc_nang')) {
            cungChucNang = palaceInfo['cung_chuc_nang']?.toString() ?? '';
          } else if (palaceInfo.containsKey('function')) {
            cungChucNang = palaceInfo['function']?.toString() ?? '';
          } else if (palaceInfo.containsKey('palace_function')) {
            cungChucNang = palaceInfo['palace_function']?.toString() ?? '';
          } else if (palaceInfo.containsKey('name')) {
            cungChucNang = palaceInfo['name']?.toString() ?? '';
          }

          print('🔍 Debug Thân - Palace $key function: $cungChucNang');

          if (cungChucNang.contains('(THÂN)') || cungChucNang.contains('(Thân)') || cungChucNang.contains('THÂN')) {
            print('✅ Debug Thân - Found THÂN palace: $key');
            // Get the palace function name (remove (THÂN) part)
            String functionName = cungChucNang
                .replaceAll('(THÂN)', '')
                .replaceAll('(Thân)', '')
                .replaceAll('THÂN', '')
                .trim();

            if (functionName.isEmpty) {
              functionName = key; // Use the key if function name is empty
            }

            print('✅ Debug Thân - Found Cung Thân: $functionName');
            return functionName;
          }
        } catch (e) {
          print('❌ Debug Thân - Error checking palace $key: $e');
          continue;
        }
      }

      print('❌ Debug Thân - No THÂN palace found');
      return 'Chưa xác định';
    } catch (e) {
      print('❌ Debug Thân - Exception in _extractCungThan: $e');
      return 'Chưa xác định';
    }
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
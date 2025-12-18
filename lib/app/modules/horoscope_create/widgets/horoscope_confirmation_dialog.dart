import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/services/horoscope_storage_service.dart';
import '../../../core/services/storage_service.dart';
import '../controllers/horoscope_create_controller.dart';
import '../../horoscope/controllers/horoscope_controller.dart';
import '../../main/controllers/main_controller.dart';

/// Dialog to confirm horoscope creation information
class HoroscopeConfirmationDialog extends StatelessWidget {
  final HoroscopeCreateController controller;

  const HoroscopeConfirmationDialog({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.r),
      ),
      backgroundColor: Colors.white,
      child: Container(
        padding: EdgeInsets.all(22.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title
            Center(
              child: Text(
                'Xác nhận thông tin lá số',
                style: TextStyle(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            SizedBox(height: 16.h),

            // Description
            Text(
              'Tử Vi Việt Nam xác nhận lại thông tin lá số của bạn:',
              style: TextStyle(
                fontSize: 16.sp,
                color: AppColors.textPrimary,
                height: 1.4,
              ),
            ),
            SizedBox(height: 12.h),

            // Information list
            Container(
              margin: EdgeInsets.only(left: 16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildInfoItem('Họ tên', controller.nameController.text),
                  _buildInfoItem('Giới tính', controller.selectedGenderDisplay),
                  _buildInfoItem('Ngày sinh', _getFormattedBirthDate()),
                  _buildInfoItem('Giờ sinh', _getFormattedBirthTime()),
                  _buildInfoItem('Năm xem', controller.selectedViewYear.value),
                  _buildInfoItem('Nơi sinh', controller.birthPlaceController.text),
                ],
              ),
            ),

            SizedBox(height: 12.h),

            // Warning message
            Text(
              'Một khi đã tạo lá số bạn sẽ không thể chính sửa thông tin. Bạn xác nhận thông tin đã nhập là chính xác?',
              style: TextStyle(
                fontSize: 16.sp,
                color: AppColors.textPrimary,

                height: 1.4,
              ),
            ),

            SizedBox(height: 24.h),

            // Action buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Get.back(),
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 12.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      side: BorderSide(
                        color: AppColors.primary,
                        width: 1.w,
                      ),
                      backgroundColor: Colors.white,
                    ),
                    child: Text(
                      'Sửa lại',
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _confirmCreation(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 12.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      elevation: 3,
                    ),
                    child: Text(
                      'Xác nhận',
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem(String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 2.h),
      child: Row(
        children: [
          Container(
            width: 4.w,
            height: 4.w,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(width: 8.w),
          Text(
            '$label: ',
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w400,
              color: AppColors.textPrimary,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getFormattedBirthDate() {
    final date = controller.selectedDate.value;
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  String _getFormattedBirthTime() {
    final birthHour = controller.selectedBirthHour;
    if (birthHour != null) {
      return '${birthHour.name} ${birthHour.timeRange}';
    }
    return controller.birthTime.value;
  }

  void _confirmCreation() async {
    try {
      // Close dialog
      Get.back();

      // Create horoscope item data
      final storageService = HoroscopeStorageService.instance;
      final existingItems = await storageService.loadHoroscopeList();

      // Calculate cung mệnh và cung thân from birth data
      final cungMenh = _calculateCungMenh();
      final cungThan = _calculateCungThan();

      print('🔮 Calculated - Cung Mệnh: $cungMenh, Cung Thân: $cungThan');

      final horoscopeItem = SavedHoroscopeItem(
        id: storageService.generateId(),
        title: storageService.generateTitle(existingItems),
        name: controller.nameController.text,
        gender: controller.selectedGenderDisplay,
        birthDate: controller.selectedDate.value,
        birthHour: _getFormattedBirthTime(),
        birthPlace: controller.birthPlaceController.text,
        viewYear: controller.selectedViewYear.value.toString(),
        isLunar: controller.selectedIsLunar.value,
        cungMenh: cungMenh, // ✅ Thêm cung mệnh
        cungThan: cungThan, // ✅ Thêm cung thân
        createdAt: DateTime.now(),
        horoscopeData: {
          // Additional data for horoscope calculation
          'name': controller.nameController.text,
          'gender': controller.selectedGenderDisplay,
          'birthDate': controller.selectedDate.value.toIso8601String(),
          'birthHour': controller.selectedBirthHour?.name ?? controller.birthTime.value,
          'birthPlace': controller.birthPlaceController.text,
          'viewYear': controller.selectedViewYear.value,
          'isLunar': controller.selectedIsLunar.value,
          'cungMenh': cungMenh,
          'cungThan': cungThan,
        },
      );

      // Save to storage
      await storageService.addHoroscopeItem(horoscopeItem);

      // Mark first time login as completed if this is the first horoscope
      if (StorageService.isFirstTimeLogin) {
        await StorageService.markFirstLoginCompleted();
        print('✅ Marked first time login as completed');
      }

      // Navigate to horoscope detail view first
      Get.offNamed(
        '/horoscope-detail',
        arguments: {
          'source': 'horoscope_create',
          'name': controller.nameController.text,
          'gender': controller.selectedGenderDisplay,
          'birthDate': controller.selectedDate.value,
          'birthHour': _getFormattedBirthTime(),
          'birthPlace': controller.birthPlaceController.text,
          'viewYear': controller.selectedViewYear.value,
          'cungMenh': cungMenh,
          'cungThan': cungThan,
          'horoscopeData': horoscopeItem.horoscopeData,
        },
      );

      // Refresh horoscope controller data if it exists
      if (Get.isRegistered<HoroscopeController>()) {
        final horoscopeController = Get.find<HoroscopeController>();
        await horoscopeController.refreshData();
      }

      // MainController no longer needs horoscope check reset
      // Navigation logic has been moved to splash screen

      print('✅ Successfully saved horoscope: ${horoscopeItem.name}');
    } catch (e) {
      print('❌ Error saving horoscope: $e');

      // Still navigate but show error
      Get.snackbar(
        'Lưu dữ liệu thất bại',
        'Không thể lưu lá số, nhưng bạn vẫn có thể xem kết quả',
        backgroundColor: const Color(0xFFFF9800),
        colorText: Colors.white,
      );

      // Navigate anyway
      Get.offNamed('/horoscope-detail', arguments: {
        'source': 'horoscope_create',
        'name': controller.nameController.text,
        'gender': controller.selectedGenderDisplay,
        'birthDate': controller.selectedDate.value,
        'birthHour': _getFormattedBirthTime(),
        'birthPlace': controller.birthPlaceController.text,
        'viewYear': controller.selectedViewYear.value,
        'cungMenh': _calculateCungMenh(),
        'cungThan': _calculateCungThan(),
        'horoscopeData': {
          'name': controller.nameController.text,
          'gender': controller.selectedGenderDisplay,
          'birthDate': controller.selectedDate.value.toIso8601String(),
          'birthHour': controller.selectedBirthHour?.name ?? controller.birthTime.value,
          'birthPlace': controller.birthPlaceController.text,
          'viewYear': controller.selectedViewYear.value,
          'isLunar': controller.selectedIsLunar.value,
        },
      });
    }
  }

  /// Calculate Cung Mệnh from API data or fallback to simple calculation
  /// Cung Mệnh = tên sao chính tinh đầu tiên trong cung có "cung_chuc_nang" chứa "MỆNH"
  String _calculateCungMenh([Map<String, dynamic>? apiData]) {
    try {
      // If we have API data, parse from it
      if (apiData != null) {
        return _extractCungMenhFromApiData(apiData);
      }

      // Fallback: Simple calculation based on birth data
      final birthYear = controller.selectedDate.value.year;
      final mainStars = [
        'Thiên Phủ', 'Liêm Trinh', 'Thiên Đồng', 'Vũ Khúc', 'Thái Dương', 'Thiên Cơ',
        'Tử Vi', 'Thái Âm', 'Tham Lang', 'Cự Môn', 'Thiên Tướng', 'Thiên Lương'
      ];

      final remainder = birthYear % 12;
      return mainStars[remainder];
    } catch (e) {
      print('❌ Error calculating Cung Mệnh: $e');
      return 'Thiên Phủ';
    }
  }

  /// Calculate Cung Thân from API data or fallback to simple calculation
  /// Cung Thân = tên cung có "cung_chuc_nang" chứa "(THÂN)"
  String _calculateCungThan([Map<String, dynamic>? apiData]) {
    try {
      // If we have API data, parse from it
      if (apiData != null) {
        return _extractCungThanFromApiData(apiData);
      }

      // Fallback: Simple mapping based on birth hour
      final birthHour = controller.selectedBirthHour?.name ?? controller.birthTime.value;
      final hourToPalaceMapping = {
        'Tý sớm': 'Mệnh',
        'Sửu': 'Phụ Mẫu',
        'Dần': 'Phúc Đức',
        'Mão': 'Điền Trạch',
        'Thìn': 'Quan Lộc',
        'Tỵ': 'Nô Bộc',
        'Ngọ': 'Thiên Di',
        'Mùi': 'Tật Ách',
        'Thân': 'Tài Bạch',
        'Dậu': 'Tử Tức',
        'Tuất': 'Phụ Thê',
        'Hợi': 'Huynh Đệ',
      };

      return hourToPalaceMapping[birthHour] ?? 'Mệnh';
    } catch (e) {
      print('❌ Error calculating Cung Thân: $e');
      return 'Mệnh';
    }
  }

  /// Extract Cung Mệnh from API data (correct logic)
  String _extractCungMenhFromApiData(Map<String, dynamic> data) {
    try {
      // Check different possible API response structures
      Map<String, dynamic>? apiData;
      if (data.containsKey('data')) {
        apiData = data['data'];
      } else if (data.containsKey('result')) {
        apiData = data['result'];
      } else {
        apiData = data;
      }

      if (apiData == null) return 'Thiên Phủ';

      // Look for palace data
      Map<String, dynamic>? palaces;
      if (apiData.containsKey('laso_details') && apiData['laso_details'] is Map<String, dynamic>) {
        final lasoDetails = apiData['laso_details'] as Map<String, dynamic>;
        if (lasoDetails.containsKey('palaces')) {
          palaces = lasoDetails['palaces'] as Map<String, dynamic>?;
        }
      } else if (apiData.containsKey('palaces')) {
        palaces = apiData['palaces'] as Map<String, dynamic>?;
      }

      if (palaces == null) return 'Thiên Phủ';

      // Find palace with MỆNH function
      for (String key in palaces.keys) {
        final palaceInfo = palaces[key];
        if (palaceInfo is! Map<String, dynamic>) continue;

        final cungChucNang = palaceInfo['cung_chuc_nang']?.toString() ?? '';

        // Check if this palace has MỆNH function
        if (cungChucNang.contains('MỆNH')) {
          // Get first main star name
          final chinhTinh = palaceInfo['chinh_tinh'];
          if (chinhTinh is List && chinhTinh.isNotEmpty) {
            final firstStar = chinhTinh[0];
            if (firstStar is Map<String, dynamic>) {
              final starName = firstStar['name']?.toString() ?? '';
              if (starName.isNotEmpty) {
                print('✅ Found Cung Mệnh from API: $starName');
                return starName;
              }
            }
          }
        }
      }

      return 'Vô chính diệu';
    } catch (e) {
      print('❌ Error extracting Cung Mệnh from API: $e');
      return 'Thiên Phủ';
    }
  }

  /// Extract Cung Thân from API data (correct logic)
  String _extractCungThanFromApiData(Map<String, dynamic> data) {
    try {
      // Check different possible API response structures
      Map<String, dynamic>? apiData;
      if (data.containsKey('data')) {
        apiData = data['data'];
      } else if (data.containsKey('result')) {
        apiData = data['result'];
      } else {
        apiData = data;
      }

      if (apiData == null) return 'Mệnh';

      // Look for palace data
      Map<String, dynamic>? palaces;
      if (apiData.containsKey('laso_details') && apiData['laso_details'] is Map<String, dynamic>) {
        final lasoDetails = apiData['laso_details'] as Map<String, dynamic>;
        if (lasoDetails.containsKey('palaces')) {
          palaces = lasoDetails['palaces'] as Map<String, dynamic>?;
        }
      } else if (apiData.containsKey('palaces')) {
        palaces = apiData['palaces'] as Map<String, dynamic>?;
      }

      if (palaces == null) return 'Mệnh';

      // Find palace with (THÂN) indicator
      for (String key in palaces.keys) {
        final palaceInfo = palaces[key];
        if (palaceInfo is! Map<String, dynamic>) continue;

        final cungChucNang = palaceInfo['cung_chuc_nang']?.toString() ?? '';

        // Check if this palace has (THÂN) indicator
        if (cungChucNang.contains('(THÂN)')) {
          // Extract palace name by removing (THÂN)
          String palaceName = cungChucNang.replaceAll('(THÂN)', '').trim();
          if (palaceName.isNotEmpty) {
            print('✅ Found Cung Thân from API: $palaceName');
            return palaceName;
          }
        }
      }

      return 'Mệnh';
    } catch (e) {
      print('❌ Error extracting Cung Thân from API: $e');
      return 'Mệnh';
    }
  }
}
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/services/horoscope_storage_service.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/services/horoscope_api_service.dart';
import '../../../core/services/device_registration_service.dart';
import '../../../core/models/horoscope_api_models.dart';
import '../controllers/horoscope_create_controller.dart';
import '../../horoscope/controllers/horoscope_controller.dart';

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

      // Show loading dialog
      Get.dialog(
        PopScope(
          canPop: false,
          child: Center(
            child: Container(
              padding: EdgeInsets.all(28.w),
              margin: EdgeInsets.symmetric(horizontal: 32.w),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20.r),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 20.r,
                    offset: Offset(0, 8.h),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Loading indicator with gradient background
                  Container(
                    width: 64.w,
                    height: 64.w,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppColors.primary.withValues(alpha: 0.1),
                          AppColors.primary.withValues(alpha: 0.05),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                        strokeWidth: 3.w,
                      ),
                    ),
                  ),
                  SizedBox(height: 20.h),
                  Text(
                    'Đang tạo lá số mới',
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                      decoration: TextDecoration.none,
                      letterSpacing: 0.2,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    'Vui lòng đợi trong giây lát',
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w400,
                      color: AppColors.textSecondary,
                      decoration: TextDecoration.none,
                      height: 1.4,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    'Hệ thống đang xử lý và tạo ảnh',
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w400,
                      color: AppColors.textSecondary.withValues(alpha: 0.8),
                      decoration: TextDecoration.none,
                      height: 1.3,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
        barrierDismissible: false,
      );

      // Get device ID
      final deviceId = await DeviceRegistrationService.getDeviceId();

      // Prepare API input data
      final birthHourString = controller.selectedBirthHour?.displayText ?? controller.birthTime.value;
      final apiInput = HoroscopeInput(
        deviceId: deviceId,
        hoTen: controller.nameController.text,
        gioiTinh: controller.selectedGenderDisplay == 'Nam' ? 'Nam' : 'Nữ',
        namXem: int.parse(controller.selectedViewYear.value),
        dlNgay: controller.selectedDate.value.day,
        dlThang: controller.selectedDate.value.month,
        dlNam: controller.selectedDate.value.year,
        dlGio: HoroscopeApiService.getHourFromString(birthHourString),
        dlPhut: HoroscopeApiService.getMinuteFromString(birthHourString),
        location: controller.birthPlaceController.text,
      );

      debugPrint('🚀 Calling /laso/create API...');

      // Call first API: /laso/create
      final apiService = HoroscopeApiService();
      final createResponse = await apiService.createHoroscope(apiInput);

      if (!createResponse.success) {
        Get.back();
        Get.snackbar(
          'Lỗi tạo lá số',
          createResponse.message ?? 'Không thể tạo lá số, vui lòng thử lại',
          backgroundColor: const Color(0xFFFF5252),
          colorText: Colors.white,
        );
        return;
      }

      debugPrint('✅ /laso/create successful, laso_id: ${createResponse.lasoId}');

      // Calculate cung mệnh và cung thân from API data
      final cungMenh = _calculateCungMenh(createResponse.data?.horoscopeDetails);
      final cungThan = _calculateCungThan(createResponse.data?.horoscopeDetails);

      debugPrint('🔮 Calculated - Cung Mệnh: $cungMenh, Cung Thân: $cungThan');

      // Save to local storage for offline access
      final storageService = HoroscopeStorageService.instance;
      final existingItems = await storageService.loadHoroscopeList();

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
        cungMenh: cungMenh,
        cungThan: cungThan,
        createdAt: DateTime.now(),
        horoscopeData: {
          // Include original form data
          'name': controller.nameController.text,
          'gender': controller.selectedGenderDisplay,
          'birthDate': controller.selectedDate.value.toIso8601String(),
          'birthHour': controller.selectedBirthHour?.name ?? controller.birthTime.value,
          'birthPlace': controller.birthPlaceController.text,
          'viewYear': controller.selectedViewYear.value,
          'isLunar': controller.selectedIsLunar.value,
          'cungMenh': cungMenh,
          'cungThan': cungThan,
          // Include API response data
          'laso_id': createResponse.lasoId,
          'api_response': createResponse.data?.toJson(),
          'image_url': createResponse.data?.imageUrl,
          'input_summary': createResponse.data?.inputSummary,
          'horoscope_details': createResponse.data?.horoscopeDetails,
        },
      );

      // Save to storage
      await storageService.addHoroscopeItem(horoscopeItem);

      // Mark first time login as completed if this is the first horoscope
      if (StorageService.isFirstTimeLogin) {
        await StorageService.markFirstLoginCompleted();
        debugPrint('✅ Marked first time login as completed');
      }

      // Hide loading dialog
      Get.back();

      // Navigate to horoscope detail view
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
          // Pass API data for immediate use
          'apiResponse': createResponse,
        },
      );

      // Refresh horoscope controller data if it exists
      if (Get.isRegistered<HoroscopeController>()) {
        final horoscopeController = Get.find<HoroscopeController>();
        await horoscopeController.refreshData();
      }

      debugPrint('✅ Successfully created horoscope via API: ${controller.nameController.text}');
    } catch (e) {
      debugPrint('❌ Error creating horoscope via API: $e');

      // Log specific error types for better debugging
      if (e.toString().contains('500')) {
        debugPrint('🔍 Server error detected (500) - backend issue, not client issue');
      } else if (e.toString().contains('timeout')) {
        debugPrint('🔍 Timeout error detected - network or server response too slow');
      } else if (e.toString().contains('connection')) {
        debugPrint('🔍 Connection error detected - network connectivity issue');
      }

      debugPrint('🚨 App will continue with local fallback calculation');

      // Hide loading dialog
      Get.back();

      // Show error and navigate anyway with local calculation
      Get.snackbar(
        'Lỗi kết nối',
        'Không thể tạo lá số qua mạng, sẽ sử dụng tính toán cục bộ',
        backgroundColor: const Color(0xFFFF9800),
        colorText: Colors.white,
      );

      // Fallback: navigate with local calculation
      final cungMenh = _calculateCungMenh();
      final cungThan = _calculateCungThan();

      Get.offNamed('/horoscope-detail', arguments: {
        'source': 'horoscope_create',
        'name': controller.nameController.text,
        'gender': controller.selectedGenderDisplay,
        'birthDate': controller.selectedDate.value,
        'birthHour': _getFormattedBirthTime(),
        'birthPlace': controller.birthPlaceController.text,
        'viewYear': controller.selectedViewYear.value,
        'cungMenh': cungMenh,
        'cungThan': cungThan,
        'horoscopeData': {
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
      debugPrint('❌ Error calculating Cung Mệnh: $e');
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
      debugPrint('❌ Error calculating Cung Thân: $e');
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
                debugPrint('✅ Found Cung Mệnh from API: $starName');
                return starName;
              }
            }
          }
        }
      }

      return 'Vô chính diệu';
    } catch (e) {
      debugPrint('❌ Error extracting Cung Mệnh from API: $e');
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
            debugPrint('✅ Found Cung Thân from API: $palaceName');
            return palaceName;
          }
        }
      }

      return 'Mệnh';
    } catch (e) {
      debugPrint('❌ Error extracting Cung Thân from API: $e');
      return 'Mệnh';
    }
  }
}
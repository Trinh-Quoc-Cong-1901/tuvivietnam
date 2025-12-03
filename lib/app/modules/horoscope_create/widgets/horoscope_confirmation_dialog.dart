import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../controllers/horoscope_create_controller.dart';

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

  void _confirmCreation() {
    // Close dialog
    Get.back();

    // Navigate to horoscope result view
    Get.offNamed(
      '/horoscope-result',
      arguments: {
        'name': controller.nameController.text,
        'gender': controller.selectedGenderDisplay,
        'birthDate': controller.selectedDate.value,
        'birthHour': _getFormattedBirthTime(),
        'birthPlace': controller.birthPlaceController.text,
        'horoscopeData': {
          // Additional data for horoscope calculation
          'name': controller.nameController.text,
          'gender': controller.selectedGenderDisplay,
          'birthDate': controller.selectedDate.value.toIso8601String(),
          'birthHour': controller.selectedBirthHour?.name ?? controller.birthTime.value,
          'birthPlace': controller.birthPlaceController.text,
          'viewYear': controller.selectedViewYear.value,
          'isLunar': controller.selectedIsLunar.value,
        },
      },
    );
  }
}
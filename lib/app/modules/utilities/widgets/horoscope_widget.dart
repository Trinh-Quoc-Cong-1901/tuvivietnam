import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../controllers/utilities_controller.dart';
import '../../../core/constants/app_colors.dart';

/// Horoscope Widget
/// Widget hiển thị tử vi hôm nay
class HoroscopeWidget extends StatelessWidget {
  final UtilitiesController controller;

  const HoroscopeWidget({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tử vi hôm nay',
            style: TextStyle(
              fontSize: 20.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: 16.h),
          Container(
            padding: EdgeInsets.all(20.w),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Obx(() {
              if (controller.isLoadingHoroscope.value) {
                return Container(
                  height: 100.h,
                  alignment: Alignment.center,
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                  ),
                );
              }

              final horoscope = controller.horoscopeInfo.value;
              if (horoscope == null) return SizedBox();

              return Column(
                children: [
                  _buildHoroscopeUserInfo(horoscope),
                  SizedBox(height: 20.h),
                  _buildHoroscopeShouldDo(horoscope.shouldDo),
                  SizedBox(height: 20.h),
                  _buildHoroscopeShouldNotDo(horoscope.shouldNotDo),
                  SizedBox(height: 20.h),
                  _buildHoroscopeLuckyColors(),
                  SizedBox(height: 20.h),
                  _buildHoroscopeLuckyNumbers(horoscope.luckyNumbers),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }

  /// Build horoscope user info
  /// Tạo thông tin người dùng trong tử vi
  Widget _buildHoroscopeUserInfo(HoroscopeInfo horoscope) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Color(0xFFEEF4FF), // Background xanh nhạt
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.primary), // Viền xanh
      ),
      child: Stack(
        children: [
          // Main content
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                horoscope.name,
                style: TextStyle(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              SizedBox(height: 8.h),
              Container(
                height: 1.h,
                color: Color(0xFFC7D7FE),
              ),
              SizedBox(height: 8.h),
              Text(
                '${horoscope.birthDate} - ${horoscope.zodiacInfo}',
                style: TextStyle(
                  fontSize: 16.sp,
                  color: Color(0xFF434343),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          // Check icon at top right
          Positioned(
            top: 0,
            right: 0,
            child: Container(
              width: 32.w,
              height: 32.w,
              decoration: BoxDecoration(
                color: Color(0xFFFAC414), // Màu vàng
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.check,
                color: Colors.white,
                size: 18.sp,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Build should do section
  /// Tạo phần việc nên làm
  Widget _buildHoroscopeShouldDo(List<String> shouldDo) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Việc nên làm:',
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(height: 12.h),
        ...shouldDo.map((item) => Padding(
          padding: EdgeInsets.only(bottom: 8.h),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 6.w,
                height: 6.w,
                margin: EdgeInsets.only(top: 6.h),
                decoration: BoxDecoration(
                  color: AppColors.textPrimary,
                  shape: BoxShape.circle,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  item,
                  style: TextStyle(
                    fontSize: 16.sp,
                    color: AppColors.textPrimary,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        )),
      ],
    );
  }

  /// Build should not do section
  /// Tạo phần việc không nên làm
  Widget _buildHoroscopeShouldNotDo(List<String> shouldNotDo) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Việc không nên làm:',
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(height: 12.h),
        ...shouldNotDo.map((item) => Padding(
          padding: EdgeInsets.only(bottom: 8.h),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 6.w,
                height: 6.w,
                margin: EdgeInsets.only(top: 6.h),
                decoration: BoxDecoration(
                  color: AppColors.textPrimary,
                  shape: BoxShape.circle,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  item,
                  style: TextStyle(
                    fontSize: 16.sp,
                    color: AppColors.textPrimary,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        )),
      ],
    );
  }

  /// Build lucky colors section
  /// Tạo phần màu hợp
  Widget _buildHoroscopeLuckyColors() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Màu hợp:',
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(height: 12.h),
        Row(
          children: [
            Container(
              width: 40.w,
              height: 40.w,
              decoration: BoxDecoration(
                color: Colors.purple,
                shape: BoxShape.circle,
              ),
            ),
            SizedBox(width: 16.w),
            Container(
              width: 40.w,
              height: 40.w,
              decoration: BoxDecoration(
                color: Colors.cyan,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Build lucky numbers section
  /// Tạo phần các số may mắn
  Widget _buildHoroscopeLuckyNumbers(List<int> luckyNumbers) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Các số may mắn:',
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(height: 12.h),
        Row(
          children: luckyNumbers.map((number) {
            return Container(
              margin: EdgeInsets.only(right: 12.w),
              width: 48.w,
              height: 48.w,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: Color(0xFF8098F9), width: 2.w),
              ),
              alignment: Alignment.center,
              child: Text(
                '$number',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF8098F9),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../controllers/horoscope_controller.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/pattern_background.dart';
import '../../../routes/app_pages.dart';
import '../../../core/widgets/active_sheet_card.dart';
import '../../../core/widgets/premium_card_widget.dart';
import '../widgets/saved_sheets_list.dart';

class HoroscopeView extends GetView<HoroscopeController> {
  const HoroscopeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.primary,
      child: RefreshIndicator(
        onRefresh: controller.refreshData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Stack(
            children: [
              // Background layers
              PatternBackground.utilities(),
              PatternBackground.utilitiesCircle(),
              // Foreground content
              SafeArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 16.h),
                    _buildHeader(),
                    SizedBox(height: 20.h),
                    _buildActiveSheetCard(),
                    SizedBox(height: 36.h),
                    _buildPremiumCard(),
                    SizedBox(height: 20.h),
                    _buildSheetListSection(),
                    SizedBox(height: 24.h),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Khám phá lá số của bạn',
            style: TextStyle(
              fontSize: 16.sp,
              color: Colors.white,
              fontWeight: FontWeight.w400,
            ),
          ),
          SizedBox(height: 4.h),
          Obx(() {
            // Safety check for controller availability
            if (!Get.isRegistered<HoroscopeController>()) {
              return Text(
                'Xin chào!',
                style: TextStyle(
                  fontSize: 18.sp,
                  color: AppColors.white,
                  fontWeight: FontWeight.w700,
                ),
              );
            }

            return Text(
              'Xin chào, ${controller.userName.value}!',
              style: TextStyle(
                fontSize: 18.sp,
                color: AppColors.white,
                fontWeight: FontWeight.w700,
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildActiveSheetCard() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Obx(() {
        // Safety check for controller availability
        if (!Get.isRegistered<HoroscopeController>()) {
          return const SizedBox.shrink();
        }

        // If no horoscopes exist, show create prompt
        if (!controller.hasHoroscopes) {
          return _buildCreateHoroscopePrompt();
        }

        final sheet = controller.activeSheet.value;
        if (sheet == null) {
          return _buildCreateHoroscopePrompt();
        }

        return ActiveSheetCard(
          sheet: sheet,
          genderLabel: controller.genderLabel(sheet.gender),
          onUpgradeTap: _navigateToUpgrade,
        );
      }),
    );
  }

  /// Build a prompt card to create first horoscope
  Widget _buildCreateHoroscopePrompt() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(24.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12.r,
            offset: Offset(0, 6.h),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(
            Icons.stars_rounded,
            size: 48.sp,
            color: AppColors.primary,
          ),
          SizedBox(height: 16.h),
          Text(
            'Tạo lá số đầu tiên',
            style: TextStyle(
              fontSize: 18.sp,
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            'Bắt đầu hành trình khám phá bản thân\nqua lá số tử vi của bạn',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14.sp,
              color: AppColors.textSecondary,
              height: 1.4,
            ),
          ),
          SizedBox(height: 20.h),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Get.toNamed(Routes.HOROSCOPE_CREATE),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.white,
                padding: EdgeInsets.symmetric(vertical: 14.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16.r),
                ),
                elevation: 3,
              ),
              child: Text(
                'Tạo lá số ngay',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Extract navigation logic outside Obx to avoid reactive conflicts
  void _navigateToUpgrade() {
    try {
      // Navigate to premium upgrade screen
      Get.toNamed(Routes.PREMIUM_UPGRADE, arguments: {
        'source': 'horoscope_card'
      });
    } catch (e) {
      print('❌ Navigation to premium upgrade failed: $e');
    }
  }

  Widget _buildSheetListSection() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10.r,
              offset: Offset(0, 4.h),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Lá số của bạn',
                  style: TextStyle(
                    fontSize: 18.sp,
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                TextButton.icon(
                  onPressed: () => Get.toNamed(Routes.HOROSCOPE_CREATE),
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                    backgroundColor: const Color(0xFFEEF4FF),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                  ),
                  icon: Icon(Icons.add, size: 15.sp, color: const Color(0xFF2D31A6)),
                  label: Text(
                    'Thêm',
                    style: TextStyle(
                      fontSize: 16.sp,
                      color: const Color(0xFF2D31A6),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            Obx(() {
              // Safety check for controller availability
              if (!Get.isRegistered<HoroscopeController>()) {
                return const SizedBox.shrink();
              }

              // Use a concrete list to register Rx dependency inside Obx
              final sheets = controller.savedSheets.toList();
              return SavedSheetsList(
                sheets: sheets,
                genderColor: controller.genderColor,
                genderLabel: controller.genderLabel,
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildPremiumCard() {
    return PremiumCardWidget(
      remainingFreeReadings: 3,
      status: PremiumStatus.free,
    );
  }


}

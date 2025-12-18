import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../controllers/profile_controller.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/controllers/premium_controller.dart';
import '../../../core/widgets/pattern_background.dart';
import '../../../core/widgets/positioned_user_avatar.dart';
import '../../../core/widgets/premium_card_widget.dart';
import '../../../core/utils/device_utils.dart';

class ProfileView extends GetView<ProfileController> {
  const ProfileView({super.key});

  /// Get current premium status from storage
  PremiumStatus get _currentPremiumStatus {
    if (StorageService.hasPremiumLifetime) {
      return PremiumStatus.unlimited;
    }

    final sheetsCount = StorageService.horoscopeSheetsCount;
    if (sheetsCount > 0) {
      return PremiumStatus.limited;
    }

    return PremiumStatus.free;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.primary,
      child: Stack(
        children: [
          // Pattern background
          PatternBackground.eventCountdown(),
          // Main content
          SafeArea(
            child: Column(
              children: [
                _buildHeader(),
                Expanded(
                  child: Container(
                    margin: EdgeInsets.only(top: 16.h),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(16.r),
                        topRight: Radius.circular(16.r),
                      ),
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          SizedBox(height: 60.h), // Space for positioned avatar
                          _buildUserInfo(),
                          SizedBox(height: 20.h),
                          _buildPremiumCard(),
                          SizedBox(height: 20.h),
                          _buildAccountDetails(),
                          SizedBox(height: 20.h),
                          _buildLogoutButton(),
                          SizedBox(height: 40.h),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Positioned avatar on top of white content
          PositionedUserAvatar.defaultProfile(),
          // Positioned huuhan/vohan image (only for limited and unlimited)
          _currentPremiumStatus != PremiumStatus.free
            ? Positioned(
                top: 78.h,
                right: 148.w,
                child: Transform.rotate(
                  angle: 0.3,
                  child: Image.asset(
                    _currentPremiumStatus == PremiumStatus.unlimited
                      ? 'assets/images/vohan.png'
                      : 'assets/images/huuhan.png',
                    width: 29.w,
                  ),
                ),
              )
            : SizedBox.shrink(),
          // No positioned image for free accounts
        ],
      ),
    );
  }

  /// Build header section
  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Text(
            'Cá nhân',
            style: TextStyle(
              fontSize: 24.sp,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          

        ],
      ),
    );
  }


  /// Build user info
  Widget _buildUserInfo() {
    return Obx(() => Column(
      children: [
        Text(
          controller.userName.value,
          style: TextStyle(
            fontSize: 24.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(height: 2.h),
        Text(
          controller.userEmail.value,
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.w400,
            color: Color(0xFF595959),
          ),
        ),
      ],
    ));
  }


  /// Build account details section
  Widget _buildAccountDetails() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Chi tiết tài khoản',
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: 12.h),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12.r),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 5,
                  offset: Offset(0, 2),
                ),
              ],
              border: Border.all(
          color: Color(0xFFEAECF0),
          width: 1.w,
        ),
            ),
            child: InkWell(
              onTap: controller.goToProfileDetails,
              borderRadius: BorderRadius.circular(12.r),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: DeviceUtils.isIPad ? 20.w : 16.w,
                  vertical: DeviceUtils.isIPad ? 16.h : 12.h,
                ),
                child: Row(
                  children: [
                    // Leading icon
                    SizedBox(
                      width: DeviceUtils.isIPad ? 48.w : 40.w,
                      height: DeviceUtils.isIPad ? 48.w : 40.w,
                      child: Image.asset(
                        'assets/icons/avatarmini.png',
                        fit: BoxFit.contain,
                      ),
                    ),
                    SizedBox(width: DeviceUtils.isIPad ? 20.w : 16.w),
                    // Title and subtitle
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Thông tin cá nhân',
                            style: TextStyle(
                              fontSize: DeviceUtils.isIPad ? 18.sp : 16.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            'Quản lý chi tiết tài khoản',
                            style: TextStyle(
                              fontSize: DeviceUtils.isIPad ? 16.sp : 14.sp,
                              color: Color(0xFF595959),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Trailing icon
                    Icon(
                      Icons.chevron_right,
                      color: Color(0xFF8C8C8C),
                      size: DeviceUtils.isIPad ? 28.sp : 24.sp,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Build premium card with automatic status detection
  Widget _buildPremiumCard() {
    return PremiumCardWidget();
  }

  /// Build logout button
  Widget _buildLogoutButton() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20.w),
      width: double.infinity,
      child: OutlinedButton(
        onPressed: controller.logout,
        style: OutlinedButton.styleFrom(
          padding: EdgeInsets.symmetric(vertical: 12.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
          ),
          side: BorderSide(
            color: Color(0xFFBFBFBF),
            width: 1.w,
          ),
          backgroundColor: Colors.white,
        ),
        child: Text(
          'Đăng xuất',
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}
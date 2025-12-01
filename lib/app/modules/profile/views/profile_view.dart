import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../controllers/profile_controller.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/pattern_background.dart';
import '../widgets/premium_card_widget.dart';

class ProfileView extends GetView<ProfileController> {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Stack(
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
                          SizedBox(height: 30.h),
                          Obx(() => PremiumCardWidget(
                            remainingFreeReadings: controller.remainingFreeReadings.value,
                            onUpgradeTap: controller.handleStateTransition,
                            status: controller.premiumStatus.value,
                          )),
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
          Positioned(
            top: 90.h, // Position to overlap on white content
            left: 0,
            right: 0,
            child: _buildUserAvatar(),
          ),
          // Positioned huuhan/vohan image (only for limited and unlimited)
          Obx(() => controller.premiumStatus.value != PremiumStatus.free
            ? Positioned(
                top: 78.h,
                right: 148.w,
                child: Transform.rotate(
                  angle: 0.3,
                  child: Image.asset(
                    controller.premiumStatus.value == PremiumStatus.unlimited
                      ? 'assets/images/vohan.png'
                      : 'assets/images/huuhan.png',
                    width: 29.w,
                  ),
                ),
              )
            : SizedBox.shrink(),
          ),
          // Positioned vohan image for free account (on top of card)
          Obx(() => controller.premiumStatus.value == PremiumStatus.free
            ? Positioned(
                top: 235.h, // Position above the free card
                right: 30.w,
                child: Transform.rotate(
                  angle: 0.1,
                  child: Image.asset(
                    'assets/images/vohan.png',
                    width: 82.w,
                  ),
                ),
              )
            : SizedBox.shrink(),
          ),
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

  /// Build user avatar
  Widget _buildUserAvatar() {
    return Center(
      child: Container(
        width: 80.w,
        height: 80.w,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: Colors.white,
            width: 1.w,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 10,
              offset: Offset(0, 5),
            ),
          ],
        ),
        child: ClipOval(
          child: Image.asset(
            'assets/icons/avatar.png',
            width: 80.w,
            height: 80.w,
            fit: BoxFit.cover,
          ),
        ),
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

  /// Build premium card
  Widget _buildPremiumCard() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF444CE7),
            Color(0xFF8098F9),
          ],
        ),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: Color(0xFF6172F3),
          width: 1.w,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Background decorative image
          Positioned(
            right: -20.w,
            top: -20.h,
            child: Opacity(
              opacity: 0.3,
              child: Image.asset(
                'assets/images/pattern.png',
                width: 120.w,
                height: 120.w,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return SizedBox(width: 120.w, height: 120.w);
                },
              ),
            ),
          ),
          // Background image behind "Mua Ngay" button
          Positioned(
            left: 0.w,
            bottom: -20.h,
            child: Opacity(
              opacity: 1,
              child: Image.asset(
                'assets/images/Success.png',
                width: 143.w,
                
              ),
            ),
          ),
          // Main content
          Padding(
            padding: EdgeInsets.all(16.w),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Tài khoản Premium',
                        style: TextStyle(
                          fontSize: 22.sp,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textOnPrimary,
                        ),
                      ),
                      Obx(() => Text(
                        'Còn ${controller.remainingFreeReadings.value} lá số tử vi được xem\nmiễn phí',
                        style: TextStyle(
                          fontSize: 15.sp,
                          color: Colors.white,
                          height: 1.4,
                          fontWeight: FontWeight.w500,
                        ),
                      )),
                      SizedBox(height: 8.h),
                      GestureDetector(
                        onTap: controller.upgradeToPremium,
                        child: Container(
                          padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 6.h),
                          decoration: BoxDecoration(
                            color: Color(0xFFE3E3E3),
                            borderRadius: BorderRadius.circular(24.r),
                            border: Border.all(
                              color: Colors.white,
                              width: 2.w,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.1),
                                blurRadius: 4,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Text(
                            'Mua Ngay',
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF2D31A6),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Crown icon
                Container(
                  child: Image.asset(
                    'assets/images/huuhan.png',
                    width: 98.w,
                    
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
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
            child: ListTile(
              leading: Image.asset(
                'assets/icons/avatarmini.png',
                width: 40.w,
              ),
              title: Text(
                'Thông tin cá nhân',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              subtitle: Text(
                'Quản lý chi tiết tài khoản',
                style: TextStyle(
                  fontSize: 14.sp,
                  color: Color(0xFF595959),
                ),
              ),
              trailing: Icon(
                Icons.chevron_right,
                color: Color(0xFF8C8C8C),
              ),
              onTap: controller.goToProfileDetails,
            ),
          ),
        ],
      ),
    );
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
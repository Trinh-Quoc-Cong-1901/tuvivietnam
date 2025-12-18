import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tu_vi_dau_so/app/core/constants/app_colors.dart';
import '../../../core/utils/device_utils.dart';

/// Logout Bottom Sheet Widget
/// Widget bottom sheet đăng xuất
class LogoutBottomSheet extends StatelessWidget {
  final VoidCallback? onLogout;

  const LogoutBottomSheet({
    super.key,
    this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24.r),
          topRight: Radius.circular(24.r),
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            DeviceUtils.isIPad ? 20.w : 24.w, 
            DeviceUtils.isIPad ? 16.h : 24.h, 
            DeviceUtils.isIPad ? 20.w : 24.w, 
            DeviceUtils.isIPad ? 16.h : 24.h
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Warning icon
              Center(
                child: Container(
                  width: 33.w,
                  height: 33.w,
                  decoration: BoxDecoration(
                    color: Color(0xFF3538CD),
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '!',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20.sp,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
              SizedBox(height: DeviceUtils.isIPad ? 12.h : 18.h),
              // Title
              Text(
                'Bạn có chắc chắn muốn đăng xuất',
                style: TextStyle(
                  fontSize: DeviceUtils.isIPad ? 18.sp : 20.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
                textAlign: TextAlign.left,
              ),
              SizedBox(height: DeviceUtils.isIPad ? 4.h : 6.h),
              // Description
              Text(
                'Khi đăng xuất, bạn sẽ mất toàn bộ dữ liệu trong ứng dụng!',
                style: TextStyle(
                  fontSize: DeviceUtils.isIPad ? 16.sp : 18.sp,
                  fontWeight: FontWeight.w400,
                  color: Color(0xFF434343),
                  height: 1.4,
                ),
                textAlign: TextAlign.left,
              ),
              SizedBox(height: DeviceUtils.isIPad ? 20.h : 32.h),
              // Buttons
              Column(
                children: [
                  // Back button (blue) with gradient border
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16.r),
                      gradient: LinearGradient(
                        colors: [Color(0x1FFFFFFF), Color(0x00FFFFFF)],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                    padding: EdgeInsets.all(2.w), // Border width
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(14.r), // Inner radius
                      ),
                      child: ElevatedButton(
                        onPressed: () => Get.back(),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(vertical: 12.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14.r),
                          ),
                          elevation: 0,
                          shadowColor: Colors.transparent,
                        ),
                        child: Text(
                          'Quay lại',
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: DeviceUtils.isIPad ? 8.h : 12.h),
                  // Logout button (gray) without border
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Get.back();
                        onLogout?.call();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFFF5F5F5),
                        foregroundColor: AppColors.textPrimary,
                        padding: EdgeInsets.symmetric(vertical: 12.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16.r),
                        ),
                        elevation: 0,
                        shadowColor: Colors.transparent,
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
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Static method to show logout bottom sheet
  /// Phương thức static để hiển thị logout bottom sheet
  static void show({VoidCallback? onLogout}) {
    Get.bottomSheet(
      LogoutBottomSheet(onLogout: onLogout),
      backgroundColor: Colors.transparent,
      isDismissible: false,
      enableDrag: false,
    );
  }
}
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Locked content widget that allows using a limited premium sheet.
class PremiumUsageLockedContent extends StatelessWidget {
  final String previewText;
  final int remainingSheets;
  final VoidCallback onUseTap;
  final VoidCallback onUpgradeTap;
  final bool isLoading;
  final String title;
  final String description;
  final String useButtonText;
  final String upgradeButtonText;
  final String? iconAsset;

  const PremiumUsageLockedContent({
    super.key,
    required this.previewText,
    required this.remainingSheets,
    required this.onUseTap,
    required this.onUpgradeTap,
    this.isLoading = false,
    this.title = 'Gói Premium',
    this.description = 'Bạn đang có lá số Premium. Bạn có muốn sử dụng 1 lá số để xem nội dung chi tiết không?',
    this.useButtonText = 'SỬ DỤNG 1 LÁ SỐ PREMIUM',
    this.upgradeButtonText = 'ĐĂNG KÝ NGAY',
    this.iconAsset = 'assets/images/vohan.png',
  });

  bool get _hasRemaining => remainingSheets > 0;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          previewText,
          style: TextStyle(
            fontSize: 16.sp,
            color: const Color(0xFF2E2E2E),
            height: 1.6,
            fontFamily: 'SVN-Gilroy',
          ),
        ),
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(20.w),
          child: Column(
            children: [
              if (iconAsset != null)
                SizedBox(
                  child: Center(
                    child: Transform.rotate(
                      angle: -0.2,
                      child: Image.asset(
                        iconAsset!,
                        width: 92.w,
                      ),
                    ),
                  ),
                ),
              Text(
                title,
                style: TextStyle(
                  fontSize: 24.sp,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF2D3282),
                  fontFamily: 'SVN-Gilroy',
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                description,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFF434343),
                  fontFamily: 'SVN-Gilroy',
                ),
              ),
              SizedBox(height: 12.h),
              _buildRemainingInfo(),
              SizedBox(height: 20.h),
              _buildActionButton(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRemainingInfo() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 16.w),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FB),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: const Color(0xFFE5E7EB),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.info_outline,
            size: 16.sp,
            color: const Color(0xFF667085),
          ),
          SizedBox(width: 8.w),
          Text(
            _hasRemaining
                ? 'Còn lại: $remainingSheets lá số premium'
                : 'Bạn chưa có lá số premium',
            style: TextStyle(
              fontSize: 14.sp,
              color: const Color(0xFF667085),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton() {
    final buttonText = _hasRemaining ? useButtonText : upgradeButtonText;
    final onTap = _hasRemaining ? onUseTap : onUpgradeTap;

    return Opacity(
      opacity: isLoading ? 0.7 : 1.0,
      child: IgnorePointer(
        ignoring: isLoading,
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFFF5E2AE),
                Color(0xFFFFFAEE),
                Color(0xFFDBC896),
                Color(0xFFFFFBF0),
                Color(0xFFF5E2AE),
              ],
            ),
            borderRadius: BorderRadius.circular(23.r),
          ),
          padding: EdgeInsets.all(2.w),
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: const Color(0xFF6172F3),
              borderRadius: BorderRadius.circular(22.r),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(22.r),
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 12.h),
                  child: Center(
                    child: isLoading
                        ? SizedBox(
                            width: 18.w,
                            height: 18.w,
                            child: const CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : Text(
                            buttonText,
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              fontFamily: 'SVN-Gilroy',
                            ),
                          ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

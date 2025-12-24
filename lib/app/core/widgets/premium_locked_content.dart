import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Widget to display premium locked content with upgrade prompt
class PremiumLockedContent extends StatelessWidget {
  final String previewText;
  final VoidCallback onUpgradeTap;
  final String title;
  final String description;
  final String buttonText;
  final String? iconAsset;

  const PremiumLockedContent({
    super.key,
    required this.previewText,
    required this.onUpgradeTap,
    this.title = 'Gói Premium',
    this.description = 'Nâng cấp tài khoản lên Premium để xem nội dung chi tiết các cung và xem thêm tiểu vận, đại vận, lời khuyên cho bạn.',
    this.buttonText = 'ĐĂNG KÝ NGAY',
    this.iconAsset = 'assets/images/vohan.png',
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Preview text with ellipsis
        Text(
          previewText,
          style: TextStyle(
            fontSize: 16.sp,
            color: const Color(0xFF2E2E2E),
            height: 1.6,
            fontFamily: 'SVN-Gilroy',
          ),
        ),

        // Premium upgrade container
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(20.w),
          child: Column(
            children: [
              // Icon (crown or custom icon)
              if (iconAsset != null)
                SizedBox(
                  child: Center(
                    child: Transform.rotate(
                      angle: -0.2, // Rotate slightly to make it straighter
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

              SizedBox(height: 20.h),

              _buildGradientButton(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildGradientButton() {
    return Container(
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
      padding: EdgeInsets.all(2.w), // Border width
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: const Color(0xFF6172F3),
          borderRadius: BorderRadius.circular(22.r), // Inner radius = outer - border
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onUpgradeTap,
            borderRadius: BorderRadius.circular(22.r),
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 12.h),
              child: Center(
                child: Text(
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
    );
  }
}
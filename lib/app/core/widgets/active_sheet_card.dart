import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../modules/horoscope/controllers/horoscope_controller.dart';
import '../constants/app_colors.dart';

/// Reusable card showing the active horoscope sheet
class ActiveSheetCard extends StatelessWidget {
  final HoroscopeSheet sheet;
  final String genderLabel;
  final VoidCallback? onUpgradeTap;

  const ActiveSheetCard({
    super.key,
    required this.sheet,
    required this.genderLabel,
    this.onUpgradeTap,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(18.r);
    return InkWell(
      onTap: onUpgradeTap,
      borderRadius: radius,
      child: Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF9CB8FF), Color(0xFF5062E5)],
        ),
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 10.r,
            offset: Offset(0, 10.h),
          ),
          // Subtle ambient shadow for depth
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20.r,
            offset: Offset(0, 10.h),
          ),
        ],
      ),
      padding: EdgeInsets.all(1.5.w),
      child: Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          borderRadius: radius,
          color: const Color(0xFF5062E5),
          image: const DecorationImage(
            image: AssetImage('assets/images/background_card.png'),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(Color(0xFF4f58ea), BlendMode.srcATop),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${sheet.name} ($genderLabel)',
              style: TextStyle(
                fontSize: 18.sp,
                color: AppColors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 8.h),
            Row(
              children: [
                Image.asset(
                  'assets/icons/ngaysinh.png',
                  width: 18.w,
                  height: 18.w,
                  color: Colors.white,
                ),
                SizedBox(width: 8.w),
                Text(
                  '${sheet.birthDate} (${sheet.calendarType})',
                  style: TextStyle(
                    fontSize: 15.sp,
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(width: 10.w),
                Icon(Icons.circle, color: Colors.white, size: 6.w),
                SizedBox(width: 10.w),
                Image.asset(
                  'assets/icons/giosinh.png',
                  width: 18.w,
                  color: Colors.white,
                ),
                SizedBox(width: 6.w),
                Text(
                  sheet.timeRange,
                  style: TextStyle(
                    fontSize: 15.sp,
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            Container(
              padding: EdgeInsets.all(5.w),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.08),
                borderRadius: BorderRadius.circular(14.r),
                border: Border.all(color: Colors.white.withOpacity(0.6)),
              ),
              child: Row(
                children: [
                  Container(
                    child: Image.asset(
                  'assets/images/menhthan.png',
                  width: 46.w,
                ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        RichText(
                          text: TextSpan(
                            style: TextStyle(
                              fontSize: 15.sp,
                              color: AppColors.white,
                              fontWeight: FontWeight.w500,
                            ),
                            children: [
                              const TextSpan(text: 'Cung mệnh: '),
                              TextSpan(
                                text: sheet.destiny,
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15.sp,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 6.h),
                        RichText(
                          text: TextSpan(
                            style: TextStyle(
                              fontSize: 15.sp,
                              color: AppColors.white,
                              fontWeight: FontWeight.w500,
                            ),
                            children: [
                              const TextSpan(text: 'Cung thân: '),
                              TextSpan(
                                text: sheet.body,
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15.sp,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (onUpgradeTap != null) ...[
              SizedBox(height: 12.h),
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(color: Colors.white.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.star, color: Colors.white, size: 18.sp),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Text(
                        'Nâng cấp để xem chi tiết lá số',
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: Colors.white,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    Icon(Icons.arrow_forward_ios, color: Colors.white, size: 14.sp),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
      ),
    );
  }
}

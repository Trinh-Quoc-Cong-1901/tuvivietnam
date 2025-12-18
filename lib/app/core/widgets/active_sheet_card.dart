import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../modules/horoscope/controllers/horoscope_controller.dart';
import '../constants/app_colors.dart';
import '../utils/device_utils.dart';

/// Reusable card showing the active horoscope sheet
class ActiveSheetCard extends StatelessWidget {
  final HoroscopeSheet sheet;
  final String genderLabel;
  final VoidCallback? onTap;
  final VoidCallback? onUpgradeTap;

  const ActiveSheetCard({
    super.key,
    required this.sheet,
    required this.genderLabel,
    this.onTap,
    this.onUpgradeTap,
  });

  /// Format time range to add parentheses around time period
  /// Example: "Tuất 19h - 21h" -> "Tuất (19h - 21h)"
  String _formatTimeRange(String timeRange) {
    // Check if timeRange contains time period (format: "Name XhXX - XhXX")
    final RegExp timePattern = RegExp(r'^(.+?)\s+(\d+h\s*-\s*\d+h)$');
    final match = timePattern.firstMatch(timeRange);

    if (match != null) {
      final hourName = match.group(1); // e.g., "Tuất"
      final timeSpan = match.group(2); // e.g., "19h - 21h"
      return '$hourName ($timeSpan)';
    }

    // Return original if pattern doesn't match
    return timeRange;
  }

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(18.r);
    return InkWell(
      onTap: onTap ?? onUpgradeTap,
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
            DeviceUtils.isIPad 
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Image.asset(
                          'assets/icons/ngaysinh.png',
                          width: 20.w,
                          height: 20.w,
                          color: Colors.white,
                        ),
                        SizedBox(width: 10.w),
                        Text(
                          '${sheet.birthDate} (${sheet.calendarType})',
                          style: TextStyle(
                            fontSize: 16.sp,
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 6.h),
                    Row(
                      children: [
                        Image.asset(
                          'assets/icons/giosinh.png',
                          width: 20.w,
                          color: Colors.white,
                        ),
                        SizedBox(width: 10.w),
                        Text(
                          _formatTimeRange(sheet.timeRange),
                          style: TextStyle(
                            fontSize: 16.sp,
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                )
              : Row(
                  children: [
                    Image.asset(
                      'assets/icons/ngaysinh.png',
                      width: 18.w,
                      height: 18.w,
                      color: Colors.white,
                    ),
                    SizedBox(width: 8.w),
                    Flexible(
                      child: Text(
                        '${sheet.birthDate} (${sheet.calendarType})',
                        style: TextStyle(
                          fontSize: 15.sp,
                          color: Colors.white,
                          fontWeight: FontWeight.w500,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Icon(Icons.circle, color: Colors.white, size: 4.w),
                    SizedBox(width: 8.w),
                    Image.asset(
                      'assets/icons/giosinh.png',
                      width: 18.w,
                      color: Colors.white,
                    ),
                    SizedBox(width: 6.w),
                    Flexible(
                      child: Text(
                        _formatTimeRange(sheet.timeRange),
                        style: TextStyle(
                          fontSize: 15.sp,
                          color: Colors.white,
                          fontWeight: FontWeight.w500,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                  ],
                ),
            SizedBox(height: 12.h),
            Container(
              padding: EdgeInsets.all(5.w),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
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
            
          ],
        ),
      ),
      ),
    );
  }
}

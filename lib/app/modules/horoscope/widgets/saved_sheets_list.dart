import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../controllers/horoscope_controller.dart';
import '../../../core/constants/app_colors.dart';

/// List of saved horoscope sheets with styling consistent across screens.
class SavedSheetsList extends StatelessWidget {
  final List<HoroscopeSheet> sheets;
  final Color Function(HoroscopeGender) genderColor;
  final String Function(HoroscopeGender) genderLabel;
  final Function(HoroscopeSheet)? onSheetTap;

  const SavedSheetsList({
    super.key,
    required this.sheets,
    required this.genderColor,
    required this.genderLabel,
    this.onSheetTap,
  });

  /// Format time range to add parentheses around time period
  /// Example: "Dần 3h - 5h" -> "Dần (3h - 5h)"
  String _formatTimeRange(String timeRange) {
    // Check if timeRange contains time period (format: "Name XhXX - XhXX")
    final RegExp timePattern = RegExp(r'^(.+?)\s+(\d+h\s*-\s*\d+h)$');
    final match = timePattern.firstMatch(timeRange);

    if (match != null) {
      final hourName = match.group(1); // e.g., "Dần"
      final timeSpan = match.group(2); // e.g., "3h - 5h"
      return '$hourName ($timeSpan)';
    }

    // Return original if pattern doesn't match
    return timeRange;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: sheets.map((sheet) {
        final genderClr = genderColor(sheet.gender);
        final borderClr = sheet.gender == HoroscopeGender.female
            ? const Color(0xFFFCCEEE)
            : const Color(0xFFABEFC6);
        final backgroundClr = sheet.gender == HoroscopeGender.female
            ? const Color(0xFFFDF2FA)
            : const Color(0xFFECFDF3);
        return GestureDetector(
          onTap: onSheetTap != null ? () => onSheetTap!(sheet) : null,
          child: Container(
            width: double.infinity,
            margin: EdgeInsets.only(bottom: 12.h),
            padding: EdgeInsets.all(14.w),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: AppColors.greyLight),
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
                    sheet.title,
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: const Color(0xFF444CE7),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  _GenderPill(
                    label: genderLabel(sheet.gender),
                    color: genderClr,
                    borderColor: borderClr,
                    backgroundColor: backgroundClr,
                  ),
                ],
              ),
              SizedBox(height: 8.h),
              Text(
                sheet.name,
                style: TextStyle(
                  fontSize: 17.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                'Cung mệnh: ${sheet.destiny}',
                style: TextStyle(
                  fontSize: 14.sp,
                  color: Color(0xFF434343),
                  fontWeight: FontWeight.w400,
                ),
              ),
              Text(
                'Cung thân: ${sheet.body}',
                style: TextStyle(
                  fontSize: 14.sp,
                  color: Color(0xFF434343),
                  fontWeight: FontWeight.w400,
                ),
              ),
              SizedBox(height: 10.h),
              Row(
                children: [
                  Image.asset(
                  'assets/icons/ngaysinh.png',
                  width: 18.w,
                  height: 18.w,
                  color: Color(0xFF8C8C8C),
                ),
                  SizedBox(width: 6.w),
                  Text(
                    '${sheet.birthDate} (${sheet.calendarType})',
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: Color(0xFF434343),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Image.asset(
                  'assets/icons/giosinh.png',
                  width: 18.w,
                  height: 18.w,
                  color: Color(0xFF8C8C8C),
                ),
                  SizedBox(width: 6.w),
                  Flexible(
                    child: Text(
                      _formatTimeRange(sheet.timeRange),
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: Color(0xFF434343),
                        fontWeight: FontWeight.w500,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        );
      }).toList(),
    );
  }
}

class _GenderPill extends StatelessWidget {
  final String label;
  final Color color;
  final Color borderColor;
  final Color backgroundColor;

  const _GenderPill({
    required this.label,
    required this.color,
    required this.borderColor,
    required this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8.w,
            height: 8.w,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: 6.w),
          Text(
            label,
            style: TextStyle(
              fontSize: 12.sp,
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

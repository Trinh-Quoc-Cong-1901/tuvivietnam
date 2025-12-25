import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constants/app_colors.dart';
import '../controllers/compatibility_couple_controller.dart';

class CouplePersonContent extends StatelessWidget {
  const CouplePersonContent({
    super.key,
    required this.person,
    required this.isMe,
    required this.controller,
  });

  final CouplePerson person;
  final bool isMe;
  final CompatibilityCoupleController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              isMe ? 'Lá số của tôi' : controller.counterpartLabel,
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
                color: Color(0xFF444CE7),
              ),
            ),
            _buildGenderTag(person.gender),
          ],
        ),
        SizedBox(height: 4.h),
        Text(
          person.name,
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.textBlack,
          ),
        ),
        SizedBox(height: 12.h),
        Text(
          'Cung mệnh: ${person.destiny}',
          style: TextStyle(fontSize: 16.sp, color: Color(0xFF434343)),
        ),
        SizedBox(height: 4.h),
        Text(
          'Cung thân: ${person.cungThan}',
          style: TextStyle(fontSize: 16.sp, color: Color(0xFF434343)),
        ),
        SizedBox(height: 12.h),
        Row(
          children: [
            Image.asset(
              'assets/icons/ngaysinh.png',
              width: 20.sp,
              errorBuilder: (context, error, stackTrace) {
                print('❌ Birth date icon failed to load: $error');
                return Icon(
                  Icons.calendar_month,
                  size: 18.sp,
                  color: AppColors.grey,
                );
              },
            ),
            SizedBox(width: 6.w),
            Text(
              '${person.birthDate}(${person.calendarType})',
              style: TextStyle(
                fontSize: 16.sp,
                color: Color(0xFF434343),
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(width: 12.w),
            Image.asset(
              'assets/icons/giosinh.png',
              width: 20.sp,
              errorBuilder: (context, error, stackTrace) {
                print('❌ Birth time icon failed to load: $error');
                return Icon(
                  Icons.access_time,
                  size: 18.sp,
                  color: AppColors.grey,
                );
              },
            ),
            SizedBox(width: 6.w),
            Text(
              person.timeRange,
              style: TextStyle(
                fontSize: 16.sp,
                color: Color(0xFF434343),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildGenderTag(CoupleGender gender) {
    final tagColor = controller.getGenderColor(gender);
    final bgColor = controller.getBackgroundColor(gender);
    final borderColor = controller.getBorderColor(gender);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: borderColor, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6.r,
            height: 6.r,
            decoration: BoxDecoration(color: tagColor, shape: BoxShape.circle),
          ),
          SizedBox(width: 4.w),
          Text(
            controller.getGenderLabel(gender),
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.bold,
              color: tagColor,
            ),
          ),
        ],
      ),
    );
  }
}

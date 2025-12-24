import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../controllers/horoscope_detail_controller.dart';

/// Reusable widget for viewing horoscope interpretation
class InterpretationButton extends GetView<HoroscopeDetailController> {
  final VoidCallback? onTap;
  final String? text;
  final Color? backgroundColor;
  final Color? textColor;
  final Color? iconColor;
  final IconData? icon;
  final List<BoxShadow>? boxShadow;

  const InterpretationButton({
    super.key,
    this.onTap,
    this.text,
    this.backgroundColor,
    this.textColor,
    this.iconColor,
    this.icon,
    this.boxShadow,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50.h,
      decoration: BoxDecoration(
        color: backgroundColor ?? const Color(0xFF6172F3),
        borderRadius: BorderRadius.circular(18.r),
        boxShadow: boxShadow ?? [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap ?? controller.navigateToInterpretation,
          borderRadius: BorderRadius.circular(18.r),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon ?? Icons.visibility_outlined,
                color: iconColor ?? Colors.white,
                size: 20.sp,
              ),
              SizedBox(width: 8.w),
              Text(
                text ?? 'Xem luận giải',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  color: textColor ?? Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
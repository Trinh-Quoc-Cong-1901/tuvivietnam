import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../constants/app_colors.dart';

/// Custom Back Button Widget
/// Widget nút back tùy chỉnh có thể tái sử dụng
class CustomBackButton extends StatelessWidget {
  final VoidCallback? onTap;
  final Color? backgroundColor;
  final Color? iconColor;
  final Color? borderColor;
  final double? width;
  final double? height;
  final double? borderRadius;
  final double? iconSize;

  const CustomBackButton({
    super.key,
    this.onTap,
    this.backgroundColor,
    this.iconColor,
    this.borderColor,
    this.width,
    this.height,
    this.borderRadius,
    this.iconSize,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap ?? () => Get.back(),
      child: Container(
        width: width ?? 38.w,
        height: height ?? 38.w,
        decoration: BoxDecoration(
          color: backgroundColor ?? Colors.white,
          borderRadius: BorderRadius.circular(borderRadius ?? 12.r),
          border: Border.all(
            color: borderColor ?? Color(0xFFD0D5DD),
            width: 1.w,
          ),
        ),
        child: Icon(
          Icons.chevron_left,
          color: iconColor ?? AppColors.textPrimary,
          size: iconSize ?? 24.sp,
        ),
      ),
    );
  }
}

/// Custom Back Button với viền trắng (dành cho background tối)
/// Custom Back Button with white border (for dark backgrounds)
class TransparentBackButton extends StatelessWidget {
  final VoidCallback? onTap;
  final Color? iconColor;
  final Color? borderColor;
  final double? width;
  final double? height;
  final double? borderRadius;
  final double? iconSize;
  final double? borderWidth;

  const TransparentBackButton({
    super.key,
    this.onTap,
    this.iconColor,
    this.borderColor,
    this.width,
    this.height,
    this.borderRadius,
    this.iconSize,
    this.borderWidth,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap ?? () => Get.back(),
      child: Container(
        width: width ?? 40.w,
        height: height ?? 40.w,
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(borderRadius ?? 12.r),
          border: Border.all(
            color: borderColor ?? Color(0xFFD0D5DD),
            width: borderWidth ?? 1.w,
          ),
        ),
        child: Icon(
          Icons.chevron_left,
          color: iconColor ?? Colors.white,
          size: iconSize ?? 24.sp,
        ),
      ),
    );
  }
}
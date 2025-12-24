import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../controllers/horoscope_detail_controller.dart';

/// Reusable widget for downloading horoscope chart
class DownloadHoroscopeButton extends GetView<HoroscopeDetailController> {
  final VoidCallback? onTap;
  final String? downloadingText;
  final String? defaultText;
  final Color? borderColor;
  final Color? backgroundColor;
  final Color? textColor;
  final Color? iconColor;

  const DownloadHoroscopeButton({
    super.key,
    this.onTap,
    this.downloadingText,
    this.defaultText,
    this.borderColor,
    this.backgroundColor,
    this.textColor,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() => Container(
      height: 50.h,
      decoration: BoxDecoration(
        border: Border.all(
          color: borderColor ?? AppColors.primary,
          width: 2.w,
        ),
        borderRadius: BorderRadius.circular(18.r),
        color: backgroundColor ?? Colors.white,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _isDisabled ? null : (onTap ?? controller.handleDownload),
          borderRadius: BorderRadius.circular(18.r),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (_isLoading)
                SizedBox(
                  width: 20.sp,
                  height: 20.sp,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.w,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      iconColor ?? AppColors.primary,
                    ),
                  ),
                )
              else
                Image.asset(
                  'assets/icons/download.png',
                  width: 20.sp,
                  height: 20.sp,
                  color: _isDisabled
                      ? (iconColor ?? const Color(0xFF3538CD)).withValues(alpha: 0.6)
                      : iconColor ?? const Color(0xFF3538CD),
                ),
              SizedBox(width: 8.w),
              Text(
                _buttonText,
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600,
                  color: _isDisabled
                      ? (textColor ?? const Color(0xFF3538CD)).withValues(alpha: 0.6)
                      : textColor ?? const Color(0xFF3538CD),
                ),
              ),
            ],
          ),
        ),
      ),
    ));
  }

  /// Check if button is in loading state
  bool get _isLoading => controller.isDownloading.value || controller.cooldownSeconds.value > 0;

  /// Check if button is disabled
  bool get _isDisabled => _isLoading;

  /// Get button text based on current state
  String get _buttonText {
    if (controller.isDownloading.value) {
      return downloadingText ?? 'Đang tải...';
    } else if (controller.cooldownSeconds.value > 0) {
      return 'Đợi ${controller.cooldownSeconds.value}s...';
    } else {
      return defaultText ?? 'Tải lá số';
    }
  }
}
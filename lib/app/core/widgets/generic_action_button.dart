import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../constants/app_colors.dart';

/// Generic action button for download, interpretation, etc.
class GenericActionButton extends StatelessWidget {
  final VoidCallback? onTap;
  final String text;
  final String? loadingText;
  final IconData? icon;
  final String? iconAsset;
  final Color? backgroundColor;
  final Color? borderColor;
  final Color? textColor;
  final Color? iconColor;
  final bool isLoading;
  final bool isDisabled;
  final List<BoxShadow>? boxShadow;

  const GenericActionButton({
    super.key,
    required this.text,
    this.onTap,
    this.loadingText,
    this.icon,
    this.iconAsset,
    this.backgroundColor,
    this.borderColor,
    this.textColor,
    this.iconColor,
    this.isLoading = false,
    this.isDisabled = false,
    this.boxShadow,
  });

  /// Factory constructor for download button style
  factory GenericActionButton.download({
    VoidCallback? onTap,
    String text = 'Tải lá số',
    String? loadingText = 'Đang tải...',
    bool isLoading = false,
    bool isDisabled = false,
  }) {
    return GenericActionButton(
      text: text,
      onTap: onTap,
      loadingText: loadingText,
      iconAsset: 'assets/icons/download.png',
      backgroundColor: Colors.white,
      borderColor: AppColors.primary,
      textColor: const Color(0xFF3538CD),
      iconColor: const Color(0xFF3538CD),
      isLoading: isLoading,
      isDisabled: isDisabled,
    );
  }

  /// Factory constructor for interpretation button style
  factory GenericActionButton.interpretation({
    VoidCallback? onTap,
    String text = 'Xem luận giải',
    IconData icon = Icons.visibility_outlined,
    String? iconAsset,
    Color backgroundColor = const Color(0xFF6172F3),
    Color textColor = Colors.white,
    Color iconColor = Colors.white,
    bool isDisabled = false,
  }) {
    return GenericActionButton(
      text: text,
      onTap: onTap,
      icon: iconAsset == null ? icon : null,
      iconAsset: iconAsset,
      backgroundColor: backgroundColor,
      textColor: textColor,
      iconColor: iconColor,
      isDisabled: isDisabled,
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.15),
          blurRadius: 8,
          offset: const Offset(0, 3),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50.h,
      decoration: BoxDecoration(
        color: backgroundColor ?? const Color(0xFF6172F3),
        border: borderColor != null
            ? Border.all(color: borderColor!, width: 2.w)
            : null,
        borderRadius: BorderRadius.circular(18.r),
        boxShadow: boxShadow,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: (isLoading || isDisabled) ? null : onTap,
          borderRadius: BorderRadius.circular(18.r),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (isLoading)
                SizedBox(
                  width: 20.sp,
                  height: 20.sp,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.w,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      iconColor ?? Colors.white,
                    ),
                  ),
                )
              else
                _buildIcon(),
              SizedBox(width: 8.w),
              Text(
                isLoading && loadingText != null ? loadingText! : text,
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600,
                  color: (isLoading || isDisabled)
                      ? (textColor ?? Colors.white).withValues(alpha: 0.6)
                      : textColor ?? Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIcon() {
    if (iconAsset != null) {
      return Image.asset(
        iconAsset!,
        width: 20.sp,
        height: 20.sp,
        color: (isLoading || isDisabled)
            ? (iconColor ?? Colors.white).withValues(alpha: 0.6)
            : iconColor ?? Colors.white,
      );
    } else if (icon != null) {
      return Icon(
        icon!,
        color: (isLoading || isDisabled)
            ? (iconColor ?? Colors.white).withValues(alpha: 0.6)
            : iconColor ?? Colors.white,
        size: 20.sp,
      );
    } else {
      return const SizedBox.shrink();
    }
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/constants/app_colors.dart';

enum SocialLoginType {
  google,
  apple,
  zalo,
}

enum ActionType {
  signIn,
  signUp,
}

class SocialLoginButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final bool isLoading;
  final SocialLoginType socialType;
  final ActionType actionType;
  final String? customText;
  final double? height;

  const SocialLoginButton({
    super.key,
    required this.socialType,
    this.onPressed,
    this.isLoading = false,
    this.actionType = ActionType.signIn,
    this.customText,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height ?? 56.h,
      child: ElevatedButton.icon(
        onPressed: isLoading ? null : onPressed,
        icon: isLoading
            ? SizedBox(
                width: 20.w,
                height: 20.w,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    _getTextColor(),
                  ),
                ),
              )
            : _buildIcon(),
        label: Text(
          isLoading ? _getLoadingText() : _getText(),
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.w600,
            color: _getTextColor(),
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: _getBackgroundColor(),
          foregroundColor: _getTextColor(),
          elevation: 0,
          side: _getBorderSide(),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.r),
          ),
        ),
      ),
    );
  }

  Widget _buildIcon() {
    String iconPath;
    IconData fallbackIcon;
    Color iconColor;

    switch (socialType) {
      case SocialLoginType.google:
        iconPath = 'assets/icons/google.png';
        fallbackIcon = Icons.g_mobiledata;
        iconColor = AppColors.primary;
        break;
      case SocialLoginType.apple:
        iconPath = 'assets/icons/apple.png';
        fallbackIcon = Icons.apple;
        iconColor = Colors.black; // Apple icon should be black
        break;
      case SocialLoginType.zalo:
        iconPath = 'assets/icons/zalo.png';
        fallbackIcon = Icons.chat;
        iconColor = Color(0xFF0068FF); // Zalo blue color
        break;
    }

    return Image.asset(
      iconPath,
      width: 24.w,
      height: 24.w,
      errorBuilder: (context, error, stackTrace) {
        return Icon(
          fallbackIcon,
          size: 24.sp,
          color: iconColor,
        );
      },
    );
  }

  String _getText() {
    if (customText != null) return customText!;

    String action = actionType == ActionType.signIn ? 'Đăng nhập' : 'Đăng ký';

    switch (socialType) {
      case SocialLoginType.google:
        return '$action bằng Google';
      case SocialLoginType.apple:
        return '$action bằng Apple';
      case SocialLoginType.zalo:
        return '$action bằng Zalo';
    }
  }

  String _getLoadingText() {
    String action = actionType == ActionType.signIn ? 'đăng nhập' : 'đăng ký';
    return 'Đang $action...';
  }

  Color _getBackgroundColor() {
    // Tất cả button đều có nền trắng theo design
    return AppColors.white;
  }

  Color _getTextColor() {
    // Tất cả button đều có text màu primary theo design
    return Color(0xFF3538CD);
  }

  BorderSide _getBorderSide() {
    // Tất cả button đều có viền giống nhau theo design
    return BorderSide(
      color: Color(0xFF8C8C8C),
      width: 1.w,
    );
  }
}
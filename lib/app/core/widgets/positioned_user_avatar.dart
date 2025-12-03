import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Reusable positioned user avatar widget
/// Can be used in Stack layout to position avatar above other content
class PositionedUserAvatar extends StatelessWidget {
  final double? top;
  final double? left;
  final double? right;
  final double? bottom;
  final double avatarSize;
  final String avatarImagePath;
  final Color borderColor;
  final double borderWidth;
  final BoxFit fit;
  final VoidCallback? onTap;
  final List<BoxShadow>? boxShadow;

  const PositionedUserAvatar({
    super.key,
    this.top,
    this.left,
    this.right,
    this.bottom,
    this.avatarSize = 80,
    this.avatarImagePath = 'assets/icons/avatar.png',
    this.borderColor = Colors.white,
    this.borderWidth = 1,
    this.fit = BoxFit.cover,
    this.onTap,
    this.boxShadow,
  });

  /// Default positioned avatar (like in profile screen)
  const PositionedUserAvatar.defaultProfile({
    super.key,
    this.top = 90,
    this.left = 0,
    this.right = 0,
    this.bottom,
    this.avatarSize = 80,
    this.avatarImagePath = 'assets/icons/avatar.png',
    this.borderColor = Colors.white,
    this.borderWidth = 1,
    this.fit = BoxFit.cover,
    this.onTap,
  }) : boxShadow = const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: Offset(0, 5),
          ),
        ];

  /// Small positioned avatar (for cards or smaller spaces)
  const PositionedUserAvatar.small({
    super.key,
    required this.top,
    this.left,
    this.right,
    this.bottom,
    this.avatarSize = 50,
    this.avatarImagePath = 'assets/icons/avatar.png',
    this.borderColor = Colors.white,
    this.borderWidth = 2,
    this.fit = BoxFit.cover,
    this.onTap,
  }) : boxShadow = const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ];

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: top?.h,
      left: left?.w,
      right: right?.w,
      bottom: bottom?.h,
      child: GestureDetector(
        onTap: onTap,
        child: Center(
          child: Container(
            width: avatarSize.w,
            height: avatarSize.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: borderColor,
                width: borderWidth.w,
              ),
              boxShadow: boxShadow ?? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: ClipOval(
              child: Image.asset(
                avatarImagePath,
                width: avatarSize.w,
                height: avatarSize.w,
                fit: fit,
                errorBuilder: (context, error, stackTrace) {
                  // Fallback to default avatar if image fails to load
                  return Container(
                    width: avatarSize.w,
                    height: avatarSize.w,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.grey,
                    ),
                    child: Icon(
                      Icons.person,
                      size: (avatarSize * 0.6).sp,
                      color: Colors.white,
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
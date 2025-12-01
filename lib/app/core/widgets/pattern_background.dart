import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Pattern Background Widget
/// Widget hiển thị pattern background có thể tái sử dụng
class PatternBackground extends StatelessWidget {
  final double? top;
  final double? left;
  final double? right;
  final double? bottom;
  final double? width;
  final double? height;
  final double opacity;

  const PatternBackground({
    super.key,
    this.top,
    this.left,
    this.right,
    this.bottom,
    this.width,
    this.height,
    this.opacity = 1.0,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: top,
      left: left,
      right: right,
      bottom: bottom,
      child: Opacity(
        opacity: opacity,
        child: Image.asset(
          'assets/images/pattern.png',
          width: width ?? 842.w,
          height: height ?? 842.w,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return SizedBox(
              width: width ?? 200.w,
              height: height ?? 200.w,
            );
          },
        ),
      ),
    );
  }

  /// Pattern Background Factory Methods
  /// Các phương thức tạo pattern background cho các trường hợp phổ biến

  /// Pattern for event countdown screen
  static Widget eventCountdown() {
    return PatternBackground(
      top: -562.w,
      left: 58.w,
      width: 842.w,
      height: 842.w,
    );
  }

  /// Pattern for utilities screen (full width)
  static Widget utilities() {
    return PatternBackground(
      top: 68.h,
      left: -600.w,
      right: -600.w,
      height: 842.h,
    );
  }

  /// Custom pattern with specific positioning
  static Widget custom({
    double? top,
    double? left,
    double? right,
    double? bottom,
    double? width,
    double? height,
    double opacity = 1.0,
  }) {
    return PatternBackground(
      top: top,
      left: left,
      right: right,
      bottom: bottom,
      width: width,
      height: height,
      opacity: opacity,
    );
  }
}
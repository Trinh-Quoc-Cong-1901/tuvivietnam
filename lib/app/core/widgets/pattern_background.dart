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
      height: 820.h,
    );
  }

  /// Circle background for utilities screen
  static Widget utilitiesCircle() {
    return Positioned(
      top: 229.h, // Điều chỉnh để phù hợp với header mới
      left: -706.5.w,
      child: Container(
        width: 1800.w,
        height: 1800.w,
        decoration: BoxDecoration(
          color: const Color(0xFFF9FAFB),
          shape: BoxShape.circle,
        ),
      ),
    );
  }

  /// Pattern for top area with specific positioning
  static Widget topPattern() {
    return PatternBackground(
      top: -644.h,
      left: -225.w,
      width: 842.24.w,
      height: 842.24.w,
      opacity: 0.5,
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

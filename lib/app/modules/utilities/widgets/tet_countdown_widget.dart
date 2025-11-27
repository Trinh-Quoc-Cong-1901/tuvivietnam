import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../controllers/utilities_controller.dart';

/// Tet Countdown Widget
/// Widget đếm ngược thời gian đến Tết
class TetCountdownWidget extends StatelessWidget {
  final UtilitiesController controller;

  const TetCountdownWidget({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    // Kiểm tra xem có nên hiển thị widget không
    if (!_shouldShowCountdown()) {
      return SizedBox.shrink();
    }

    return Obx(() => Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.r),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFF5E2AE), // Vàng kem
            Color(0xFFFFFFEE), // Trắng kem
            Color(0xFFDBC896), // Vàng đậm
            Color(0xFFFFFBF0), // Trắng
            Color(0xFFF5E2AE), // Vàng kem
          ],
          stops: [0.0, 0.25, 0.5, 0.75, 1.0],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Container(
        margin: EdgeInsets.all(2.w), // Tạo độ dày cho gradient border
        clipBehavior: Clip.hardEdge,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14.r),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF860002), // Đỏ đậm
              Color(0xFFA80003), // Đỏ
              Color(0xFFBC0005), // Đỏ đậm
            ],
            stops: [0.0, 0.5, 1.0],
          ),
        ),
        child: Stack(
          children: [
            // Tet decorations
            ..._buildTetDecorations(),
            // Main content
            Padding(
              padding: EdgeInsets.all(12.w),
              child: Column(
                children: [
                  // Title row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Tết Nguyên Đán 2026',
                        style: TextStyle(
                          fontSize: 24.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          fontFamily: 'Times New Roman',
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12.h),
                  // Countdown box
                  Center(
                    child: IntrinsicWidth(
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(6.r),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.3),
                            width: 1.w,
                          ),
                        ),
                        child: Column(
                          children: [
                            // Time numbers
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                _buildCountdownNumber(controller.tetCountdownDays.value),
                                SizedBox(width: 12.w),
                                _buildCountdownSeparator(),
                                SizedBox(width: 12.w),
                                _buildCountdownNumber(controller.tetCountdownHours.value),
                                SizedBox(width: 12.w),
                                _buildCountdownSeparator(),
                                SizedBox(width: 12.w),
                                _buildCountdownNumber(controller.tetCountdownMinutes.value),
                                SizedBox(width: 12.w),
                                _buildCountdownSeparator(),
                                SizedBox(width: 12.w),
                                _buildCountdownNumber(controller.tetCountdownSeconds.value),
                              ],
                            ),
                            // Labels
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                _buildCountdownLabel('Ngày'),
                                SizedBox(width: 22.w), // Space for ':'
                                _buildCountdownLabel('Giờ'),
                                SizedBox(width: 24.w), // Space for ':'
                                _buildCountdownLabel('Phút'),
                                SizedBox(width: 22.w), // Space for ':'
                                _buildCountdownLabel('Giây'),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ));
  }

  /// Check if countdown should be displayed
  /// Kiểm tra xem có nên hiển thị countdown không
  bool _shouldShowCountdown() {
    final now = DateTime.now();
    final tetDate = DateTime(2026, 2, 17);
    final difference = tetDate.difference(now);

    // Chỉ hiển thị khi còn dưới 100 ngày (có thể điều chỉnh theo yêu cầu)
    return difference.inDays <= 100 && difference.inDays >= 0;
  }

  /// Build Tet decorations
  /// Tạo các hiệu ứng trang trí Tết
  List<Widget> _buildTetDecorations() {
    return [
      // Top right - tet2
      Positioned(
        bottom: -15.h,
        right: 15.w,
        child: Opacity(
          opacity: 1,
          child: Transform.rotate(
            angle: 0,
            child: Image.asset(
              'assets/images/tet2.png',
              width: 28.w,
              height: 40.w,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => SizedBox(),
            ),
          ),
        ),
      ),
      // Top left - tet1
      Positioned(
        bottom: 2.h,
        right: -15.w,
        child: Opacity(
          opacity: 1,
          child: Image.asset(
            'assets/images/tet1.png',
            width: 50.w,
          ),
        ),
      ),
      // Bottom left - tet3
      Positioned(
        bottom: -14.h,
        left: -20.w,
        child: Opacity(
          opacity: 1,
          child: Transform.rotate(
            angle: -0,
            child: Image.asset(
              'assets/images/tet3.png',
              width: 65.w,
            ),
          ),
        ),
      ),
      // Bottom right - tet4
      Positioned(
        top: 26.h,
        left: 25.w,
        child: Opacity(
          opacity: 1,
          child: Image.asset(
            'assets/images/tet4.png',
            width: 20.w,
          ),
        ),
      ),
      // Middle left - tet5
      Positioned(
        top: 16.h,
        right: -8.w,
        child: Opacity(
          opacity: 0.8,
          child: Transform.rotate(
            angle: 0,
            child: Image.asset(
              'assets/images/tet5.png',
              width: 40.w,
            ),
          ),
        ),
      ),
      // Middle right - tet6
      Positioned(
        top: 45.h,
        left: -8.w,
        child: Opacity(
          opacity: 0.5,
          child: Transform.rotate(
            angle: 0,
            child: Image.asset(
              'assets/images/tet6.png',
              width: 28.w,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => SizedBox(),
            ),
          ),
        ),
      ),
    ];
  }

  /// Build countdown number with common style
  /// Tạo số đếm ngược với style chung
  Widget _buildCountdownNumber(int value) {
    return Text(
      value.toString().padLeft(2, '0'),
      style: _getCountdownNumberStyle(),
    );
  }

  /// Build countdown separator ':'
  /// Tạo dấu phân cách ':'
  Widget _buildCountdownSeparator() {
    return Text(
      ':',
      style: TextStyle(
        fontSize: 16.sp,
        color: Colors.white,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  /// Build countdown label with common style
  /// Tạo label đếm ngược với style chung
  Widget _buildCountdownLabel(String label) {
    return Text(
      label,
      style: _getCountdownLabelStyle(),
    );
  }

  /// Get common style for countdown numbers
  /// Lấy style chung cho số đếm ngược
  TextStyle _getCountdownNumberStyle() {
    return TextStyle(
      fontSize: 19.sp,
      fontWeight: FontWeight.bold,
      color: Colors.white,
      fontFamily: 'Times New Roman',
    );
  }

  /// Get common style for countdown labels
  /// Lấy style chung cho label đếm ngược
  TextStyle _getCountdownLabelStyle() {
    return TextStyle(
      fontSize: 14.sp,
      fontWeight: FontWeight.normal,
      color: Colors.white,
    );
  }
}
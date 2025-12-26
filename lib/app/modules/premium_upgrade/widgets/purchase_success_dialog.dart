import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class PurchaseSuccessDialog extends StatelessWidget {
  final int slotsAdded;
  final String totalSlots;

  const PurchaseSuccessDialog({
    super.key,
    required this.slotsAdded,
    required this.totalSlots,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Center(
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              margin: EdgeInsets.symmetric(horizontal: 40.w),
              clipBehavior: Clip.hardEdge, // Cắt phần vượt ra ngoài viền
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFFF5E2AE),
                    Color(0xFFFFFAEE),
                    Color(0xFFDBC896),
                    Color(0xFFFFFBF0),
                    Color(0xFFF5E2AE),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24.r),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.15),
                    blurRadius: 24,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  // White container content
                  Container(
                    margin: EdgeInsets.all(2.w), // 2px border
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(22.r), // 24-2 = 22
                    ),
                    child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Top gradient background
                      Container(
                        width: double.infinity,
                        height: 114.h,
                        decoration: BoxDecoration(
                          gradient: const RadialGradient(
                            colors: [
                              Color(0xFF8098F9), // Primary/500
                              Color(0xFF6172F3), // Primary/700
                            ],
                            center: Alignment.center,
                            radius: 0.7,
                          ),
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(22.r),
                            topRight: Radius.circular(22.r),
                          ),
                        ),
                      ),

              // Content section with padding
              Padding(
                padding: EdgeInsets.all(24.w),
                child: Column(
                  children: [
                    // Success title
                    Text(
                      'Mua Hàng Thành Công!',
                      style: TextStyle(
                        fontSize: 22.sp,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF2D3282),
                      ),
                      textAlign: TextAlign.center,
                    ),

                    SizedBox(height: 8.h),

                    // Subtitle
                    Text(
                      slotsAdded > 0 ? 'Đã thêm $slotsAdded lá số' : 'Đã kích hoạt gói trọn đời',
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w400,
                        color: const Color(0xFF434343),
                      ),
                      textAlign: TextAlign.center,
                    ),

                    SizedBox(height: 20.h),

                    // Total slots badge
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE0EAFF),
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '🏆',
                            style: TextStyle(fontSize: 20.sp),
                          ),
                          SizedBox(width: 8.w),
                          Text(
                            'Tổng: $totalSlots',
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF2D3282),
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 32.h),

                    // Action buttons
                    Row(
                      children: [
                  // "Mua thêm" button
                  Expanded(
                    child: Container(
                      height: 40.h,
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: const Color(0xFF6172F3),
                          width: 1.5.w,
                        ),
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                      child: TextButton(
                        onPressed: () {
                          Get.back(); // Close dialog
                          // Stay on premium page for more purchases
                        },
                        style: TextButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16.r),
                          ),
                        ),
                        child: Text(
                          'Mua thêm',
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF6172F3),
                          ),
                        ),
                      ),
                    ),
                  ),

                  SizedBox(width: 12.w),

                  // "Hoàn thành" button
                  Expanded(
                    child: Container(
                      height: 40.h,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF6172F3), Color(0xFF7A85F7)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                      child: TextButton(
                        onPressed: () {
                          Get.back(); // Close dialog
                          Get.back(result: true); // Go back to previous screen with success
                        },
                        style: TextButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16.r),
                          ),
                        ),
                        child: Text(
                          'Hoàn thành',
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      ),
                    ),
                  ],
                ),
              
                  ],
                ),
              ),
            ],
            ),
          ),

          // Cloud 1 positioned inside gradient border container
          Positioned(
            top: 20.h, // Position within gradient border
            left: -130.w,
            child: Image.asset(
              'assets/images/may1.png',
              width: 320.w,
            ),
          ),

          // Cloud 2 positioned inside gradient border container
          Positioned(
            top: 33.h, // Position within gradient border
            right: -43.w,
            child: Image.asset(
              'assets/images/may2.png',
              width: 303.w,
            ),
          ),
        ],
              ),
        ),

        // Buy icon positioned outside the frame
        Positioned(
          top: -60.h, // Position above the container
          left: 0,
          right: 0,
          child: Center(
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0.0, end: 1.0),
              duration: const Duration(milliseconds: 800),
              curve: Curves.elasticOut,
              builder: (context, value, child) {
                return Transform.scale(
                  scale: value,
                  child: Image.asset(
                    'assets/images/buy.png',
                    width: 180.w,
                  ),
                );
              },
            ),
          ),
        ),
      ],
    ),
      ),
    );
  }
}

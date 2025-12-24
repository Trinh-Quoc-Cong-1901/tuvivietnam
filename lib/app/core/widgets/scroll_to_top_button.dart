import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class ScrollToTopButton extends StatelessWidget {
  const ScrollToTopButton({
    super.key,
    required this.show,
    required this.onTap,
    this.bottom = 40,
    this.right = 20,
  });

  final RxBool show;
  final VoidCallback onTap;
  final double bottom;
  final double right;

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => AnimatedPositioned(
        duration: const Duration(milliseconds: 300),
        bottom: show.value ? bottom.h : -100.h,
        right: right.w,
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            width: 56.w,
            height: 56.w,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF6172F3),
                  Color(0xFFA4BCFD),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(28.r),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF6172F3).withValues(alpha: 0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Image.asset(
              'assets/icons/arrow.png',
              width: 32.w,
              height: 32.h,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}

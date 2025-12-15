import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class CompatibilityCardView extends StatefulWidget {
  const CompatibilityCardView({super.key});

  @override
  State<CompatibilityCardView> createState() => _CompatibilityCardViewState();
}

class _CompatibilityCardViewState extends State<CompatibilityCardView> {
  int tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        top: false,
        bottom: false,
        child: GestureDetector(
          onTap: () => Get.back(),
          child: Container(
            color: Colors.black.withOpacity(0.55),
            child: Stack(
              children: [
                Center(
                  child: GestureDetector(
                    onTap: () {},
                    child: Padding(
                      padding: EdgeInsets.all(1),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14.r),
                          border: Border.all(
                            color: const Color(0xFFEEF4FF),
                            width: 2,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12.r),
                          child: InteractiveViewer(
                            child: Image.asset(
                              tabIndex == 0
                                  ? 'assets/images/laso.png'
                                  : 'assets/images/laso.png',
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                Positioned(
                  bottom: 100.h,
                  left: 20.w,
                  right: 20.w,
                  child: GestureDetector(
                    onTap: () {},
                    child: _buildSwitchGroup(),
                  ),
                ),

                Positioned(
                  top: 120.h,
                  right: 30.w,
                  child: GestureDetector(
                    onTap: () => Get.back(),
                    child: Icon(Icons.close, color: Colors.white, size: 26.sp),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSwitchGroup() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Container(
        padding: EdgeInsets.all(4.w),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(25.r),
          border: Border.all(color: Colors.white, width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildSwitchButton("Lá số của tôi", 0),
            _buildSwitchButton("Lá của đối phương", 1),
          ],
        ),
      ),
    );
  }

  Widget _buildSwitchButton(String text, int index) {
    final isSelected = tabIndex == index;

    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => tabIndex = index),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 6.h, horizontal: 2.w),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF3538CD) : Colors.transparent,
            borderRadius: BorderRadius.circular(16.r),
          ),
          alignment: Alignment.center,
          child: Text(
            text,
            style: TextStyle(
              color: Colors.white,
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

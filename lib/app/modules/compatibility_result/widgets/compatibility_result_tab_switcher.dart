import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../controllers/compatibility_result_controller.dart';

class CompatibilityResultTabSwitcher extends StatelessWidget {
  const CompatibilityResultTabSwitcher({
    super.key,
    required this.controller,
  });

  final CompatibilityResultController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 5.h),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.black.withOpacity(0.3), width: 1.w),
        borderRadius: BorderRadius.circular(32.r),
      ),
      child: Obx(
        () => Row(
          children: [
            _tabButton("Lá số của tôi", 0),
            _tabButton(
              controller.compatibilityType.value == 'couple'
                  ? "Lá số đối phương"
                  : "Lá số đối tác",
              1,
            ),
          ],
        ),
      ),
    );
  }

  Widget _tabButton(String title, int index) {
    final isSelected = controller.selectedTab.value == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => controller.changeTab(index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          padding: EdgeInsets.symmetric(vertical: 8.h),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.backgroundBlue : Colors.white,
            borderRadius: BorderRadius.circular(28.r),
          ),
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              color: isSelected ? Color(0xFF2D31A6) : Colors.black,
            ),
          ),
        ),
      ),
    );
  }
}

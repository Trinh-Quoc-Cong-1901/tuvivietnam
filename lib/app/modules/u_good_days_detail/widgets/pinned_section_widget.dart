import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/constants/app_colors.dart';
import '../controllers/good_days_detail_controller.dart';
import 'good_day_item_widget.dart';

/// Widget hiển thị section các ngày tốt được ghìm
class PinnedSectionWidget extends StatelessWidget {
  final GoodDaysDetailController controller;

  const PinnedSectionWidget({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final pinnedItems = controller.pinnedGoodDays;
      final isEditing = controller.isEditing;

      if (pinnedItems.isEmpty) {
        return _buildEmptyState();
      }

      return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          crossAxisSpacing: 12.w,
          mainAxisSpacing: 16.h,
          childAspectRatio: 0.85,
        ),
        itemCount: pinnedItems.length,
        itemBuilder: (context, index) {
          final item = pinnedItems[index];
          return GoodDayItemWidget(
            item: item,
            onTap: isEditing
                ? () => controller.togglePin(item.id)
                : () => controller.onItemTap(item),
            overlayIconPath: isEditing ? 'assets/icons/x.png' : null,
            onOverlayTap: isEditing
                ? () => controller.togglePin(item.id)
                : null,
          );
        },
      );
    });
  }

  /// Build empty state khi không có item nào được pin
  Widget _buildEmptyState() {
    return Container(
      height: 120.h,
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: Colors.grey.shade300,
          width: 1.w,
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.push_pin_outlined,
              size: 32.sp,
              color: AppColors.textSecondary,
            ),
            SizedBox(height: 8.h),
            Text(
              'Chưa có ngày tốt được ghìm',
              style: TextStyle(
                fontSize: 14.sp,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

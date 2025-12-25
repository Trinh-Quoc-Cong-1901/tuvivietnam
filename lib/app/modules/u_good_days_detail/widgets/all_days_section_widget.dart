import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/constants/app_colors.dart';
import '../controllers/good_days_detail_controller.dart';
import 'good_day_item_widget.dart';

/// Widget hiển thị section tất cả ngày may
class AllDaysSectionWidget extends StatelessWidget {
  final GoodDaysDetailController controller;

  const AllDaysSectionWidget({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final allItems = controller.allGoodDays;
      final isEditing = controller.isEditing;

      if (allItems.isEmpty) {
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
        itemCount: allItems.length,
        itemBuilder: (context, index) {
          final item = allItems[index];
          final overlayIconPath = isEditing
              ? (item.isPinned
                  ? 'assets/icons/v.png'
                  : 'assets/icons/+.png')
              : null;
          return GoodDayItemWidget(
            item: item,
            onTap: isEditing
                ? () => controller.togglePin(item.id)
                : () => controller.onItemTap(item),
            overlayIconPath: overlayIconPath,
            onOverlayTap: isEditing
                ? () => controller.togglePin(item.id)
                : null,
          );
        },
      );
    });
  }

  /// Build empty state khi không có item nào
  Widget _buildEmptyState() {
    return Container(
      height: 200.h,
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
              Icons.calendar_today_outlined,
              size: 48.sp,
              color: AppColors.textSecondary,
            ),
            SizedBox(height: 12.h),
            Text(
              'Không có dữ liệu ngày tốt',
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
            ),
            SizedBox(height: 4.h),
            Text(
              'Vui lòng thử lại sau',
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

// lib/modules/fortune_result/widgets/fortune_result_actions_widget.dart
import 'package:tu_vi_dau_so/app/core/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Model đại diện cho một hành động (nút) trong footer kết quả.
class FortuneActionItem {
  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  FortuneActionItem({
    required this.icon,
    required this.label,
    required this.onPressed,
  });
}

/// Widget hiển thị một nhóm các nút hành động ở cuối màn hình kết quả.
class FortuneResultActionsWidget extends StatelessWidget {
  /// Danh sách các hành động cần hiển thị.
  final List<FortuneActionItem> actions;

  /// (Tùy chọn) Một widget có thể được chèn vào trước các nút hành động,
  /// ví dụ như hàng nút feedback (like/dislike).
  final Widget? precedingWidget;

  const FortuneResultActionsWidget({
    super.key,
    required this.actions,
    this.precedingWidget,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 16.h),
      child: Column(
        children: [
          if (precedingWidget != null) precedingWidget!,
          if (precedingWidget != null) SizedBox(height: 16.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: actions
                .map((action) => _buildActionButton(
                    action.icon, action.label, action.onPressed))
                .toList(),
          ),
        ],
      ),
    );
  }

  /// Hàm private để xây dựng giao diện cho một nút hành động.
  Widget _buildActionButton(
      IconData icon, String label, VoidCallback onPressed) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(8.r),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: EdgeInsets.all(10.r),
            decoration: BoxDecoration(
                color: Colors.green.shade50,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.primary.withValues(alpha: 0.5))),
            child: Icon(icon, size: 24.sp, color: AppColors.primary),
          ),
          SizedBox(height: 6.h),
          Text(label,
              style: TextStyle(
                  fontSize: 13.sp,
                  color: AppColors.primary,
                  fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}

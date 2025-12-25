import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/constants/app_colors.dart';
import '../controllers/good_days_detail_controller.dart';

/// Widget hiển thị mỗi item ngày tốt
class GoodDayItemWidget extends StatelessWidget {
  final GoodDayItem item;
  final VoidCallback onTap;
  final String? overlayIconPath;
  final VoidCallback? onOverlayTap;

  const GoodDayItemWidget({
    super.key,
    required this.item,
    required this.onTap,
    this.overlayIconPath,
    this.onOverlayTap,
  });

  @override
  Widget build(BuildContext context) {
    final overlayIconPath = this.overlayIconPath;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Main icon
          SizedBox(
            width: 36.w,
            height: 36.w,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: Image.asset(
                    item.assetPath,
                    width: 36.w,
                    height: 36.w,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      // Fallback icon nếu không load được ảnh
                      return Container(
                        width: 36.w,
                        height: 36.w,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        child: Icon(
                          Icons.calendar_today,
                          size: 20.sp,
                          color: Colors.grey.shade600,
                        ),
                      );
                    },
                  ),
                ),
                if (overlayIconPath != null)
                  Positioned(
                    top: -16.h,
                    right: -24.w,
                    child: onOverlayTap != null
                        ? GestureDetector(
                            behavior: HitTestBehavior.translucent,
                            onTap: onOverlayTap,
                            child: SizedBox(
                              width: 28.w,
                              height: 28.w,
                              child: Align(
                                alignment: Alignment.center,
                                child: Image.asset(
                                  overlayIconPath,
                                  width: 16.w,
                                  height: 16.w,
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                          )
                        : SizedBox(
                            width: 28.w,
                            height: 28.w,
                            child: Align(
                              alignment: Alignment.center,
                              child: Image.asset(
                                overlayIconPath,
                                width: 16.w,
                                height: 16.w,
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                  ),
              ],
            ),
          ),
          SizedBox(height: 6.h), // Giảm spacing
          // Title
          Flexible(
            child: Text(
              item.title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13.4.sp, // Giảm font size
                fontWeight: FontWeight.w500, // Medium weight
                color: Color(0xFF1E293B), // slate/800
                height: 1.3, // Giảm line height
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

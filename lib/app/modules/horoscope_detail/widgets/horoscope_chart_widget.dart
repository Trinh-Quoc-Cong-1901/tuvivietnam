import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/horoscope_image_widget.dart';
import '../../../core/models/horoscope_api_models.dart';
import '../controllers/horoscope_detail_controller.dart';

/// Widget for displaying horoscope chart with border and image
class HoroscopeChartWidget extends GetView<HoroscopeDetailController> {
  final VoidCallback? onTap;
  final double aspectRatio;

  const HoroscopeChartWidget({
    super.key,
    this.onTap,
    this.aspectRatio = 0.71,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w),
      padding: EdgeInsets.all(2.w),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: const Color(0xFF595959),
          width: 1.w,
        ),
        color: Colors.white,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10.r),
        child: GestureDetector(
          onTap: onTap,
          child: AspectRatio(
            aspectRatio: aspectRatio,
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10.r),
                child: Obx(() {
                  // Create horoscope item for image widget
                  final horoscopeItem = HoroscopeItem(
                    hoTen: controller.name.value,
                    gioiTinh: controller.gender.value,
                    ngaySinh: controller.birthDate.value,
                    gioSinh: controller.birthHour.value,
                    namXem: controller.viewYear.value,
                    data: controller.horoscopeData.value,
                    createdAt: DateTime.now().toIso8601String(),
                    localImagePath: controller.localImagePath.value.isEmpty ? null : controller.localImagePath.value,
                    cachedImageUrl: controller.imageUrl.value.isEmpty ? null : controller.imageUrl.value,
                  );

                  return HoroscopeImageWidget(
                    localImagePath: controller.localImagePath.value.isEmpty ? null : controller.localImagePath.value,
                    cachedImageUrl: controller.imageUrl.value.isEmpty ? null : controller.imageUrl.value,
                    horoscopeItem: horoscopeItem,
                    width: double.infinity,
                    fit: BoxFit.contain,
                    errorWidget: (context) => Container(
                      width: double.infinity,
                      color: Colors.grey[200],
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.error_outline,
                              color: Colors.grey[500],
                              size: 40.sp,
                            ),
                            SizedBox(height: 8.h),
                            Text(
                              controller.imageError.value.isEmpty
                                  ? 'Không thể hiển thị ảnh'
                                  : controller.imageError.value,
                              style: TextStyle(
                                fontSize: 14.sp,
                                color: Colors.grey[600],
                              ),
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(height: 8.h),
                            TextButton(
                              onPressed: () {},
                              child: Text(
                                'Thử lại',
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/custom_back_button.dart';
import '../../../core/widgets/pattern_background.dart';
import '../../compatibility_card/views/compatibility_card_view.dart';
import '../controllers/compatibility_detail_controller.dart';

class CompatibilityDetailView extends GetView<CompatibilityDetailController> {
  const CompatibilityDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Stack(
        children: [
          PatternBackground.eventCountdown(),

          SafeArea(
            bottom: false,
            child: Column(
              children: [
                _buildHeader(),
                Expanded(
                  child: Container(
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(28),
                        topRight: Radius.circular(28),
                      ),
                    ),
                    child: SingleChildScrollView(
                      padding: EdgeInsets.all(20.w),
                      child: Obx(() => _buildContent()),
                    ),
                  ),
                ),
              ],
            ),
          ),

          Stack(
            children: [
              Align(
                alignment: Alignment.bottomCenter,
                child: _buildNavigationBar(),
              ),

              Obx(() {
                if (!controller.isDropdownOpen.value)
                  return const SizedBox.shrink();

                return Stack(
                  children: [
                    Positioned.fill(
                      child: GestureDetector(
                        onTap: () => controller.isDropdownOpen.value = false,
                        child: Container(color: Colors.black.withOpacity(0.45)),
                      ),
                    ),

                    Positioned(
                      bottom: 70.h,
                      left: 20.w,
                      right: 20.w,
                      child: Material(
                        elevation: 32,
                        borderRadius: BorderRadius.circular(20.r),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20.r),
                            border: Border.all(
                              color: const Color(0xFF6172F3),
                              width: 2,
                            ),
                          ),
                          child: ListView.builder(
                            padding: EdgeInsets.symmetric(
                              vertical: 2.h,
                              horizontal: 10.w,
                            ),
                            shrinkWrap: true,
                            physics: const BouncingScrollPhysics(),
                            itemCount: controller.sections.length,
                            itemBuilder: (context, index) {
                              final isSelected =
                                  controller.currentIndex.value == index;
                              return InkWell(
                                borderRadius: BorderRadius.circular(14.r),
                                onTap: () {
                                  controller.selectSection(index);
                                  controller.isDropdownOpen.value = false;
                                },
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                    vertical: 8.h,
                                    horizontal: 20.w,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? const Color(0XFFEEF4FF)
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(14.r),
                                  ),
                                  child: Text(
                                    "${index + 1}. ${controller.sections[index]}",
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                      color: Color(0XFF1F1F1F),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              }),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      color: Colors.transparent,
      padding: EdgeInsets.fromLTRB(20.w, 40.h, 20.w, 15.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          TransparentBackButton(onTap: () => Get.back()),

          Text(
            'Luận Giải Lá Số',
            style: TextStyle(
              fontSize: 24.sp,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),

          GestureDetector(
            onTap: () {
              Get.dialog(
                const CompatibilityCardView(),
                barrierColor: Colors.black.withOpacity(0.92),
                barrierDismissible: true,
              );
            },
            child: Image.asset(
              'assets/icons/luangiailaso.png',
              width: 44.w,
              height: 44.h,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    final section = controller.sections[controller.currentIndex.value];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          section,
          style: TextStyle(
            fontSize: 22.sp,
            fontWeight: FontWeight.bold,
            color: const Color(0XFF713B11),
          ),
        ),
        SizedBox(height: 16.h),
        Text(
          'Bạn sinh năm Kỷ Tỵ (1989), mệnh Đại Lâm Mộc, thuộc Âm Nam, an mệnh tại Tý, cục Thủy Nhị Cục. Mệnh Mộc sinh Thủy Cục, nên cuộc đời bạn có....',
          style: TextStyle(fontSize: 15.sp, color: Colors.black87, height: 1.5),
        ),
        SizedBox(height: 10.h),
        _buildPremiumSection(),
      ],
    );
  }

  Widget _buildPremiumSection() {
    return Column(
      children: [
        Image.asset('assets/icons/premium.png', width: 100.w, height: 100.h),
        Text(
          'Gói Premium',
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontWeight.bold,
            color: const Color(0XFF2D3282),
          ),
        ),
        SizedBox(height: 2.h),
        Text(
          'Nâng cấp tài khoản lên Premium để xem nội dung chi tiết các cung và xem thêm tiêu văn, đại vận, lời khuyên cho bạn.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14.sp,
            color: const Color(0XFF434343),
            height: 1.4,
          ),
        ),
        SizedBox(height: 10.h),
        Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFFF5E2AE),
                Color(0xFFFFFAEE),
                Color(0xFFDBC896),
                Color(0xFFFFFBF0),
                Color(0xFFF5E2AE),
              ],
              stops: [0.0281, 0.3062, 0.5989, 0.8525, 1.0428],
            ),
            borderRadius: BorderRadius.circular(24.r),
          ),
          padding: EdgeInsets.all(2.w),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22.r),
            ),
            child: ElevatedButton(
              onPressed: () {
                Get.snackbar('Thông báo', 'Chức năng đăng ký Premium');
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0XFF6172F3),
                padding: EdgeInsets.symmetric(
                  vertical: 14.h,
                  horizontal: 100.w,
                ),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(22.r),
                ),
              ),
              child: Center(
                child: Text(
                  'ĐĂNG KÝ NGAY',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNavigationBar() {
    return Container(
      height: 90.h,
      padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 20.w),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, -1),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Obx(
              () => GestureDetector(
                onTap: controller.currentIndex.value > 0
                    ? controller.previousSection
                    : null,
                child: Container(
                  padding: EdgeInsets.all(10.w),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEEF4FF),
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.primary, width: 2.w),
                  ),
                  child: Image.asset(
                    'assets/icons/arrowleft.png',
                    width: 18.w,
                    height: 18.h,
                  ),
                ),
              ),
            ),
            SizedBox(width: 16.w),
            Obx(
              () => GestureDetector(
                onTap: controller.toggleDropdown,
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 20.w,
                    vertical: 10.h,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20.r),
                    border: Border.all(
                      color: const Color(0XFFD9D9D9),
                      width: 1.w,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${(controller.currentIndex.value + 1).toString().padLeft(2, '0')}/${controller.sections.length.toString().padLeft(2, '0')}',
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textBlack,
                        ),
                      ),
                      SizedBox(width: 4.w),
                      Image.asset(
                        'assets/icons/dropdown.png',
                        width: 18.w,
                        height: 18.h,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(width: 16.w),
            Obx(
              () => GestureDetector(
                onTap:
                    controller.currentIndex.value <
                        controller.sections.length - 1
                    ? controller.nextSection
                    : null,
                child: Container(
                  padding: EdgeInsets.all(10.w),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEEF4FF),
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.primary, width: 2.w),
                  ),
                  child: Image.asset(
                    'assets/icons/arrowright.png',
                    width: 18.w,
                    height: 18.h,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

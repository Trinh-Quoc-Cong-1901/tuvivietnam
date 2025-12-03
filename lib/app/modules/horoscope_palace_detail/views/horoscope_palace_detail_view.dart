import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/custom_back_button.dart';
import '../../../core/widgets/active_sheet_card.dart';
import '../controllers/horoscope_palace_detail_controller.dart';

class HoroscopePalaceDetailView extends GetView<HoroscopePalaceDetailController> {
  const HoroscopePalaceDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarBrightness: Brightness.light,
          statusBarIconBrightness: Brightness.light,
        ),
        leading: Padding(
          padding: EdgeInsets.only(left: 16.w, top: 8.h, bottom: 8.h),
          child: TransparentBackButton(
            onTap: controller.handleBackNavigation,
          ),
        ),
        title: Text(
          'Luận giải lá số',
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
      ),
      body: ClipRect(
        child: Stack(
          children: [
            // Background
            Positioned(
              top: 117.h,
              left: 200.w,
              child: Container(
                width: 271.95.w,
                decoration: const BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage('assets/images/background_muiten.png'),
                    
                  ),
                ),
              ),
            ),

            // Main content
            Column(
              children: [
                // Main scrollable content
                Expanded(
                  child: SafeArea(
                    bottom: false,
                    child: SingleChildScrollView(
                      controller: controller.scrollController,
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
                        child: Obx(() => _buildPageContent()),
                      ),
                    ),
                  ),
                ),

                // Bottom navigation
                _buildCustomBottomNavigation(context),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPageContent() {
    List<Widget> widgets = [];

    if (controller.currentPage.value == 1) {
      // Overview page
      widgets.add(ActiveSheetCard(
        sheet: controller.getHoroscopeSheet(),
        genderLabel: controller.getGenderLabel(),
      ));
      widgets.add(SizedBox(height: 20.h));
    } else if (controller.currentPage.value >= 2 && controller.currentPage.value <= 13) {
      // Palace pages
      widgets.add(_buildPalaceHeader());
      widgets.add(SizedBox(height: 20.h));
    }

    // Add interpretation section
    widgets.add(_buildInterpretationSection());

    return Column(children: widgets);
  }


  Widget _buildPalaceHeader() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF0F8FF), Color(0xFFE0F0FF)],
        ),
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Obx(() => Text(
            controller.palaceName.value,
            style: TextStyle(
              fontSize: 20.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
          )),
          SizedBox(height: 8.h),
          Text(
            'Chi tiết cung trong lá số tử vi',
            style: TextStyle(
              fontSize: 16.sp,
              color: Colors.grey[700],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInterpretationSection() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FF),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title with refresh button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Obx(() => Text(
                  controller.getInterpretationTitle(),
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF2E2E2E),
                  ),
                )),
              ),
              Obx(() => controller.interpretationError.value != null
                ? IconButton(
                    icon: Icon(
                      Icons.refresh,
                      size: 20.sp,
                      color: const Color(0xFF6BA0F4),
                    ),
                    onPressed: controller.retryLoadContent,
                    tooltip: 'Thử lại',
                  )
                : const SizedBox.shrink()),
            ],
          ),
          SizedBox(height: 12.h),

          // Content
          Obx(() => _buildContentBasedOnState()),
        ],
      ),
    );
  }

  Widget _buildContentBasedOnState() {
    if (controller.isLoadingInterpretation.value) {
      return _buildLoadingIndicator();
    }

    if (controller.interpretationError.value != null) {
      return _buildErrorContent();
    }

    return _buildSuccessContent();
  }

  Widget _buildLoadingIndicator() {
    return Column(
      children: [
        SizedBox(
          height: 40.h,
          child: Row(
            children: [
              SizedBox(
                width: 20.w,
                height: 20.w,
                child: CircularProgressIndicator(
                  strokeWidth: 2.w,
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                ),
              ),
              SizedBox(width: 12.w),
              Text(
                'Đang tải luận giải...',
                style: TextStyle(
                  fontSize: 16.sp,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
        // Loading skeleton
        ...List.generate(3, (index) => Column(
          children: [
            SizedBox(height: 12.h),
            Container(
              height: 16.h,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(4.r),
              ),
            ),
          ],
        )),
      ],
    );
  }

  Widget _buildErrorContent() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.red[50],
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: Colors.red[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.error_outline,
                color: Colors.red[600],
                size: 20.sp,
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  'Lỗi tải luận giải',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.red[600],
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Text(
            controller.interpretationError.value ?? 'Đã có lỗi xảy ra',
            style: TextStyle(
              fontSize: 14.sp,
              color: Colors.red[700],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessContent() {
    return Text(
      controller.interpretationContent.value,
      style: TextStyle(
        fontSize: 16.sp,
        color: const Color(0xFF2E2E2E),
        height: 1.6,
      ),
    );
  }

  Widget _buildCustomBottomNavigation(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Container(
      width: double.infinity,
      height: 80.h + bottomPadding,
      padding: EdgeInsets.only(
        left: 20.w,
        right: 20.w,
        top: 16.h,
        bottom: 16.h + bottomPadding,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Previous button
          Obx(() => GestureDetector(
            onTap: controller.canGoPrevious() ? () => controller.navigateToPreviousPage() : null,
            child: Container(
              width: 48.w,
              height: 48.h,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: controller.canGoPrevious()
                    ? const Color(0xFFDCE8FD)
                    : Colors.grey[300],
                border: controller.canGoPrevious()
                    ? Border.all(color: const Color(0xFF437AEE), width: 1)
                    : null,
              ),
              child: Icon(
                Icons.arrow_back_ios_new,
                color: controller.canGoPrevious() ? const Color(0xFF212121) : Colors.grey[600],
                size: 18.sp,
              ),
            ),
          )),

          SizedBox(width: 24.w),

          // Page indicator
          GestureDetector(
            onTap: () => controller.showPageSelectionDialog(),
            child: Container(
              width: 120.w,
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24.r),
                border: Border.all(
                  color: const Color(0xFF437AEE),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Obx(() => Text(
                    '${controller.currentPage.value.toString().padLeft(2, '0')}/16',
                    style: TextStyle(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                      height: 1.0,
                    ),
                    textAlign: TextAlign.center,
                  )),
                  SizedBox(width: 6.w),
                  Icon(
                    Icons.keyboard_arrow_down,
                    color: Colors.black,
                    size: 22.sp,
                  ),
                ],
              ),
            ),
          ),

          SizedBox(width: 24.w),

          // Next button
          Obx(() => GestureDetector(
            onTap: controller.canGoNext() ? () => controller.navigateToNextPage() : null,
            child: Container(
              width: 48.w,
              height: 48.h,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: controller.canGoNext()
                    ? const Color(0xFFDCE8FD)
                    : Colors.grey[300],
                border: controller.canGoNext()
                    ? Border.all(color: const Color(0xFF437AEE), width: 1)
                    : null,
              ),
              child: Icon(
                Icons.arrow_forward_ios,
                color: controller.canGoNext() ? const Color(0xFF212121) : Colors.grey[600],
                size: 18.sp,
              ),
            ),
          )),
        ],
      ),
    );
  }
}
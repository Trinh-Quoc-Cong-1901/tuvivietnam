import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'dart:developer' as developer;

import '../controllers/premium_upgrade_controller.dart';
import '../../../core/widgets/pattern_background.dart';
import '../../../core/widgets/custom_back_button.dart';
import '../../../core/models/premium_models.dart';

class PremiumUpgradeView extends GetView<PremiumUpgradeController> {
  const PremiumUpgradeView({super.key});

  @override
  Widget build(BuildContext context) {
    developer.log('🏗️ PremiumUpgradeView: Building view...');

    try {
      return Obx(() {
        final isLoading = controller.isLoading.value;

        return Stack(
          children: [
            // Background with gradient and pattern
            Stack(
              children: [
                Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFF5B7EF4),
                        Color(0xFF8F6EFF),
                      ],
                    ),
                  ),
                ),
                // Top pattern background inside gradient container
                PatternBackground.topPattern(),
              ],
            ),
            // Main content
            Scaffold(
              backgroundColor: Colors.transparent,
              body: Column(
                children: [
                  // Custom header in gradient area
                  SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Header with back button and title
                          Row(
                            children: [
                              const TransparentBackButton(),
                            ],
                          ),

                          SizedBox(height: 6.h),

                          // Title and subtitle
                          Text(
                            'Nâng cấp Premium',
                            style: TextStyle(
                              fontSize: 24.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                            textAlign: TextAlign.left,
                          ),

                          SizedBox(height: 6.h),

                          Text(
                            'Trải nghiệm tất cả các tính năng của xem lá số tử vi',
                            style: TextStyle(
                              fontSize: 18.sp,
                              fontWeight: FontWeight.w400,
                              color: Colors.white,
                            ),
                            textAlign: TextAlign.left,
                          ),
                        ],
                      ),
                    ),
                  ),


                  // White container with plans
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(20.w),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(24.r),
                          topRight: Radius.circular(24.r),
                        ),
                      ),
                      child: Column(
                        children: [
                          Expanded(
                            child: SingleChildScrollView(
                              physics: const BouncingScrollPhysics(),
                              child: _buildPremiumPlans(),
                            ),
                          ),

                          SizedBox(height: 20.h),

                          _buildUpgradeButton(),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Loading overlay
            if (isLoading) ...[
              Material(
                color: Colors.transparent,
                child: Container(
                  color: Colors.black54,
                  child: Center(
                    child: Container(
                      margin: EdgeInsets.symmetric(horizontal: 40.w),
                      padding: EdgeInsets.symmetric(
                        horizontal: 32.w,
                        vertical: 40.h,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24.r),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 56.w,
                            height: 56.w,
                            child: CircularProgressIndicator(
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                Color(0xFF444CE7),
                              ),
                              strokeWidth: 4.w,
                            ),
                          ),

                          SizedBox(height: 24.h),

                          Text(
                            'Đang xử lý thanh toán',
                            style: TextStyle(
                              fontSize: 18.sp,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF2E2E2E),
                            ),
                            textAlign: TextAlign.center,
                          ),

                          SizedBox(height: 12.h),

                          Text(
                            'Vui lòng không thoát hoặc chuyển sang ứng dụng khác',
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF757575),
                              height: 1.4,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        );
      });
    } catch (e) {
      developer.log('❌ PremiumUpgradeView: Build failed: $e');
      developer.log('❌ Stack trace: ${StackTrace.current}');

      return Scaffold(
        backgroundColor: const Color(0xFFFFFBF0),
        body: Center(
          child: Container(
            margin: EdgeInsets.all(20.w),
            padding: EdgeInsets.all(20.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.error, color: Colors.red, size: 48.sp),
                SizedBox(height: 16.h),
                Text(
                  'Có lỗi xảy ra khi tải trang',
                  style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w600),
                ),
                SizedBox(height: 16.h),
                ElevatedButton(
                  onPressed: () => Get.back(),
                  child: const Text('Quay lại'),
                ),
              ],
            ),
          ),
        ),
      );
    }
  }

  Widget _buildPremiumPlans() {
    return Obx(() {
      final plans = controller.premiumPlans;
      final selectedPlan = controller.selectedPlan;
      final expandedPlanType = controller.expandedPlanType.value;
      final isLoading = controller.isLoading.value;

      return Column(
        children: plans
            .map(
              (plan) => Opacity(
                opacity: isLoading ? 0.5 : 1.0,
                child: _buildPlanCard(plan, selectedPlan, expandedPlanType),
              ),
            )
            .toList(),
      );
    });
  }

  Widget _buildPlanCard(PremiumPlan plan, String selectedPlan, PremiumPlanType? expandedPlanType) {
    // Convert plan type to string ID for comparison
    String planId;
    String planIconPath;
    switch (plan.type) {
      case PremiumPlanType.individual:
        planId = 'plan_1';
        planIconPath = 'assets/images/goi1.png';
        break;
      case PremiumPlanType.family:
        planId = 'plan_2';
        planIconPath = 'assets/images/goi2.png';
        break;
      case PremiumPlanType.extended:
        planId = 'plan_3';
        planIconPath = 'assets/images/goi3.png';
        break;
      case PremiumPlanType.lifetime:
        planId = 'plan_4';
        planIconPath = 'assets/images/goi4.png';
        break;
    }

    final isSelected = selectedPlan == planId;
    final isExpanded = expandedPlanType == plan.type;

    return GestureDetector(
      onTap: () => controller.togglePlan(planId),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        margin: EdgeInsets.only(bottom: 8.h),
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF444CE7) : Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: isSelected ? Colors.transparent : const Color(0xFFE8E8E8),
            width: 1.w,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: const Color(0xFF444CE7).withValues(alpha: 0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ]
              : null,
        ),
        child: Column(
          children: [
            Row(
              children: [
                // Plan icon without circle background
                AnimatedScale(
                  duration: const Duration(milliseconds: 300),
                  scale: isSelected ? 1.1 : 1.0,
                  curve: Curves.elasticOut,
                  child: SizedBox(
                    width: 48.w,
                    height: 48.w,
                    child: Image.asset(
                      planIconPath,
                      width: 48.w,
                      height: 48.w,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        return Icon(
                          Icons.card_giftcard,
                          size: 48.w,
                          color: const Color(0xFF666666),
                        );
                      },
                    ),
                  ),
                ),

                SizedBox(width: 16.w),

                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Left side - Title and Subtitle
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AnimatedDefaultTextStyle(
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeInOut,
                              style: TextStyle(
                                fontSize: 18.sp,
                                fontWeight: FontWeight.w700,
                                color: isSelected ? Colors.white : const Color(0xFF2E2E2E),
                              ),
                              child: Text(plan.title),
                            ),
                            if (plan.subtitle != null && plan.subtitle!.isNotEmpty) ...[
                              SizedBox(height: 2.h),
                              AnimatedDefaultTextStyle(
                                duration: const Duration(milliseconds: 300),
                                curve: Curves.easeInOut,
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.w500,
                                  color: isSelected
                                      ? Colors.white.withValues(alpha: 0.85)
                                      : const Color(0xFF666666),
                                ),
                                child: Text(plan.subtitle!),
                              ),
                            ],
                          ],
                        ),
                      ),

                      // Right side - Price and Description
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          AnimatedDefaultTextStyle(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                            style: TextStyle(
                              fontSize: 18.sp,
                              fontWeight: FontWeight.w700,
                              color: isSelected ? Colors.white : const Color(0xFF3538CD),
                            ),
                            child: Text(plan.displayPrice),
                          ),
                          SizedBox(height: 2.h),
                          AnimatedDefaultTextStyle(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                            style: TextStyle(
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w500,
                              color: isSelected
                                  ? Colors.white.withValues(alpha: 0.85)
                                  : const Color(0xFF666666),
                            ),
                            child: Text(plan.duration),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                SizedBox(width: 12.w),
                // Expand/collapse icon with rotation animation
                AnimatedRotation(
                  turns: isExpanded ? 0.5 : 0.0, // 0.5 = 180 degrees
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                  child: TweenAnimationBuilder<Color?>(
                    tween: ColorTween(
                      begin: const Color(0xFF3538CD),
                      end: isSelected ? Colors.white : const Color(0xFF3538CD),
                    ),
                    duration: const Duration(milliseconds: 300),
                    builder: (context, color, child) {
                      return Icon(
                        Icons.keyboard_arrow_down,
                        color: color,
                        size: 20.sp,
                      );
                    },
                  ),
                ),
              ],
            ),

            // Detail groups for expanded plan with animation
            AnimatedSize(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              child: AnimatedOpacity(
                opacity: isExpanded ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 200),
                child: isExpanded && plan.detailGroups.isNotEmpty
                    ? Column(
                        children: [
                          SizedBox(height: 16.h),
                          ...plan.detailGroups.expand((group) {
                            return group.items.asMap().entries.map((entry) {
                              final index = entry.key;
                              final item = entry.value;
                              return AnimatedContainer(
                                duration: Duration(milliseconds: 300 + (index * 100)),
                                curve: Curves.easeOutBack,
                                transform: Matrix4.translationValues(
                                  isExpanded ? 0 : -20,
                                  0,
                                  0,
                                ),
                                child: Padding(
                                  padding: EdgeInsets.only(bottom: 8.h),
                                  child: Row(
                                    children: [
                                      TweenAnimationBuilder<double>(
                                        tween: Tween<double>(
                                          begin: 0.0,
                                          end: isExpanded ? 1.0 : 0.0,
                                        ),
                                        duration: Duration(milliseconds: 400 + (index * 100)),
                                        curve: Curves.elasticOut,
                                        builder: (context, value, child) {
                                          return Transform.scale(
                                            scale: value,
                                            child: Icon(
                                              Icons.check,
                                              color: Colors.white,
                                              size: 18.sp,
                                            ),
                                          );
                                        },
                                      ),
                                      SizedBox(width: 12.w),
                                      Expanded(
                                        child: AnimatedOpacity(
                                          opacity: isExpanded ? 1.0 : 0.0,
                                          duration: Duration(milliseconds: 500 + (index * 100)),
                                          child: Text(
                                            item.content,
                                            style: TextStyle(
                                              fontSize: 14.sp,
                                              fontWeight: FontWeight.w500,
                                              color: Colors.white,
                                              height: 1.3,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            });
                          }),
                        ],
                      )
                    : const SizedBox.shrink(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUpgradeButton() {
    return Obx(() {
      final isLoading = controller.isLoading.value;

      String buttonText;
      bool isEnabled;

      if (isLoading) {
        buttonText = 'ĐANG XỬ LÝ...';
        isEnabled = false;
      } else {
        buttonText = 'ĐĂNG KÝ NGAY';
        isEnabled = true;
      }

      return Container(
        width: double.infinity,
        height: 56.h,
        decoration: BoxDecoration(
          gradient: isEnabled
              ? const LinearGradient(
                  colors: [
                    Color(0xFFF5E2AE),
                    Color(0xFFFFFAEE),
                    Color(0xFFDBC896),
                    Color(0xFFFFFBF0),
                    Color(0xFFF5E2AE),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : const LinearGradient(
                  colors: [Color(0xFFE0E0E0), Color(0xFFE0E0E0)],
                ),
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Container(
          margin: EdgeInsets.all(2.w), // 2px border
          decoration: BoxDecoration(
            gradient: isEnabled
                ? const LinearGradient(
                    colors: [Color(0xFF444CE7), Color(0xFF5B5FED)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : const LinearGradient(
                    colors: [Color(0xFFF5F5F5), Color(0xFFF5F5F5)],
                  ),
            borderRadius: BorderRadius.circular(14.r), // 16-2 = 14
          ),
          child: ElevatedButton(
            onPressed: isEnabled ? controller.handleUpgrade : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent,
              shadowColor: Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14.r),
              ),
              padding: EdgeInsets.zero,
              disabledBackgroundColor: Colors.transparent,
            ),
            child: Text(
              buttonText,
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w700,
                color: isEnabled ? Colors.white : const Color(0xFF9E9E9E),
              ),
            ),
          ),
        ),
      );
    });
  }
}
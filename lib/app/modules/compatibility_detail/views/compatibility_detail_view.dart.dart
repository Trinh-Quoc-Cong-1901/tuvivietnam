import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/custom_back_button.dart';
import '../../../core/widgets/pattern_background.dart';
import '../../../core/widgets/premium_locked_content.dart';
import '../../../core/widgets/premium_usage_locked_content.dart';
import '../../../core/controllers/premium_controller.dart';
import '../../../routes/app_pages.dart';
import '../../compatibility_card/views/compatibility_card_view.dart';
import '../controllers/compatibility_detail_controller.dart';

class CompatibilityDetailView extends GetView<CompatibilityDetailController> {
  const CompatibilityDetailView({super.key});

  PremiumController get _premiumController {
    try {
      return PremiumController.instance;
    } catch (e) {
      return Get.find<PremiumController>();
    }
  }

  bool get _hasPremiumAccess {
    try {
      if (_premiumController.hasPremiumLifetime) {
        return true;
      }
      return controller.isPremiumAccess.value;
    } catch (e) {
      return controller.isPremiumAccess.value;
    }
  }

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
      padding: EdgeInsets.only(left: 16.w, top: 8.h, bottom: 8.h),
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
                CompatibilityCardView(
                  primaryImageUrl: controller.person1ImageUrl.value.isNotEmpty
                      ? controller.person1ImageUrl.value
                      : null,
                  secondaryImageUrl: controller.person2ImageUrl.value.isNotEmpty
                      ? controller.person2ImageUrl.value
                      : null,
                  isPartner: controller.compatibilityType.value == 'partner',
                ),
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
        if (_hasPremiumAccess)
          Text(
            _getPreviewText(),
            style: TextStyle(
              fontSize: 18.sp,
              color: const Color(0xFF2E2E2E),
              height: 1.6,
              fontFamily: 'SVN-Gilroy',
            ),
          )
        else
          _buildLockedContent(),
      ],
    );
  }

  Widget _buildLockedContent() {
    final remainingSheets = _premiumController.horoscopeSheetsCount;
    if (remainingSheets > 0) {
      return PremiumUsageLockedContent(
        previewText: _getPreviewText(),
        remainingSheets: remainingSheets,
        isLoading: controller.isUnlockingPremium.value,
        onUseTap: controller.unlockPremiumForCompatibility,
        onUpgradeTap: _onUpgradeTap,
        description: 'Nâng cấp Premium để luận giải nghiệp duyên cặp đôi: xác định là phúc duyên hay nghiệp nợ, mức độ gắn bó qua đại vận, xu hướng đồng hành hay phân ly về hậu vận, cùng chìa khóa hóa giải để bền lâu.',
        iconAsset: 'assets/icons/premium.png',
      );
    }
    return PremiumLockedContent(
      previewText: _getPreviewText(),
      onUpgradeTap: _onUpgradeTap,
      description: 'Nâng cấp Premium để luận giải nghiệp duyên cặp đôi: xác định là phúc duyên hay nghiệp nợ, mức độ gắn bó qua đại vận, xu hướng đồng hành hay phân ly về hậu vận, cùng chìa khóa hóa giải để bền lâu.',
      iconAsset: 'assets/icons/premium.png',
    );
  }

  Future<void> _onUpgradeTap() async {
    try {
      final result = await Get.toNamed(Routes.PREMIUM_UPGRADE, arguments: {
        'source': 'compatibility_detail'
      });
      if (result == true) {
        await controller.unlockPremiumForCompatibility();
      }
    } catch (e) {
      debugPrint('❌ Navigation to premium upgrade failed: $e');
      Get.snackbar('Lỗi', 'Không thể mở màn hình nâng cấp Premium');
    }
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

  String _getPreviewText() {
    final isPartner = controller.compatibilityType.value == 'partner';
    final index = controller.currentIndex.value;

    if (isPartner) {
      const partnerTexts = [
        'Phân tích tính cách, cách phản ứng cảm xúc và mức độ tương thích giữa hai người.',
        'Đánh giá cách hai bạn phối hợp, giao tiếp, phân chia vai trò và tác động của nhau trong công việc.',
        'Xem khả năng kiếm tiền, quản lý tài chính và mức độ hỗ trợ, bổ sung tài vận cho nhau.',
        'Phân tích mức độ tin tưởng, sự ổn định trong mối quan hệ và khả năng xây dựng gắn kết.',
        'Đánh giá vận trình theo thời gian, các giai đoạn thuận – nghịch và mức độ đồng hành.',
      ];
      if (index >= 0 && index < partnerTexts.length) {
        return partnerTexts[index];
      }
      return 'Phân tích tổng quan về mối quan hệ đối tác và khả năng đồng hành lâu dài.';
    }

    const coupleTexts = [
      'Đánh giá đời sống cảm xúc, mức độ gắn kết, sự thấu hiểu và khả năng hòa hợp giữa hai người trong mối quan hệ.',
      'Phân tích cách hai bạn phối hợp, ảnh hưởng lẫn nhau, hỗ trợ hay cản trở nhau trong quá trình làm việc và phát triển.',
      'Xem mức độ hỗ trợ, bổ sung và tác động của mỗi người đến tài chính, sự nghiệp và định hướng phát triển chung.',
      'Phân tích sự ổn định trong sinh hoạt, nếp sống gia đình và cách hai bạn xây dựng tổ ấm bền vững.',
      'Đánh giá đường con cái, mối liên kết với con và sự phù hợp trong việc nuôi dạy, đồng hành cùng con.',
      'Xem mối quan hệ là phúc hay nghiệp, những ràng buộc sâu xa và xu hướng gắn bó lâu dài về sau.',
    ];

    if (index >= 0 && index < coupleTexts.length) {
      return coupleTexts[index];
    }
    return 'Luận giải tổng quan về mức độ hòa hợp và sự gắn kết của hai bạn.';
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/custom_back_button.dart';
import '../../../core/widgets/horoscope_share_button.dart';
import '../widgets/compatibility_result_tab_switcher.dart';
import '../../../core/widgets/pattern_background.dart';
import '../controllers/compatibility_result_controller.dart';
import '../../../core/widgets/scroll_to_top_button.dart';
import '../../../core/widgets/generic_horoscope_chart.dart';
import '../../../core/widgets/generic_action_button.dart';
import '../../../core/widgets/zoomable_horoscope_dialog.dart';

class CompatibilityResultView extends GetView<CompatibilityResultController> {
  const CompatibilityResultView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          PatternBackground.eventCountdown(),

          SafeArea(
            bottom: false,
            child: SingleChildScrollView(
              controller: controller.scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                children: [
                  _buildHeader(),
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(28.r),
                        topRight: Radius.circular(28.r),
                      ),
                    ),
                    padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 15.h),
                    child: Column(
                      children: [
                        CompatibilityResultTabSwitcher(
                          controller: controller,
                        ),
                        SizedBox(height: 20.h),
                        _buildHoroscopeCard(),
                        SizedBox(height: 24.h),
                        _buildActionButtons(),
                        SizedBox(height: 16.h),
                        _buildOverview(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          ScrollToTopButton(
            show: controller.showScrollToTop,
            onTap: controller.scrollToTop,
            bottom: 60,
            right: 16,
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      color: Colors.transparent,
      padding: EdgeInsets.fromLTRB(18.w, 12.h, 12.w, 18.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          TransparentBackButton(
            onTap: controller.smartBackNavigation,
          ),

          Text(
            'Hai lá số được tạo',
            style: TextStyle(
              fontSize: 22.sp,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),

          Obx(() => HoroscopeShareButton(
            imageUrl: controller.currentTabImageUrl,
            secondaryImageUrl: controller.selectedTab.value == 0
                ? controller.person2ImageUrl
                : controller.person1ImageUrl,
            title: controller.compatibilityType.value == 'couple'
                ? 'Lá số tương hợp cặp đôi'
                : 'Lá số tương hợp đối tác',
            subtitle: 'Hai lá số được tạo',
            iconColor: Colors.white,
            iconSize: 28.w,
            padding: EdgeInsets.zero,
          )),
        ],
      ),
    );
  }

  Widget _buildHoroscopeCard() {
    return Obx(() => GenericHoroscopeChart(
      onTap: () => _showZoomDialog(Get.context),
      aspectRatio: 0.7,
      imageUrl: controller.currentTabImageUrl,
      placeholder: Container(
        color: Colors.grey[200],
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.favorite_outline,
                color: Colors.grey[500],
                size: 48,
              ),
              const SizedBox(height: 8),
              Obx(() => Text(
                controller.selectedTab.value == 0
                    ? 'Lá số của tôi sẽ hiển thị tại đây'
                    : (controller.compatibilityType.value == 'couple'
                        ? 'Lá số đối phương sẽ hiển thị tại đây'
                        : 'Lá số đối tác sẽ hiển thị tại đây'),
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
                textAlign: TextAlign.center,
              )),
            ],
          ),
        ),
      ),
    ));
  }

  void _showZoomDialog(BuildContext? context) {
    if (context == null) {
      return;
    }
    final horoscopeItem = controller.buildHoroscopeItemForTab(
      controller.selectedTab.value,
    );
    final imageUrl = controller.currentTabImageUrl;
    if (horoscopeItem == null || imageUrl == null || imageUrl.isEmpty) {
      Get.snackbar(
        "Thông báo",
        "Chưa có ảnh lá số để phóng to",
      );
      return;
    }

    ZoomableHoroscopeDialog.show(
      context: context,
      cachedImageUrl: imageUrl,
      horoscopeItem: horoscopeItem,
      errorWidget: (context) => Container(
        color: Colors.black26,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                color: Colors.white,
                size: 48.sp,
              ),
              SizedBox(height: 16.h),
              Text(
                'Không thể hiển thị ảnh',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16.sp,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          flex: 44,
          child: Obx(() {
            final isLoading = controller.isDownloading.value;
            final cooldownSeconds = controller.cooldownSeconds.value;
            final isDisabled = isLoading || cooldownSeconds > 0;
            final buttonText = cooldownSeconds > 0
                ? 'Đợi ${cooldownSeconds}s...'
                : 'Tải lá số';
            return GenericActionButton.download(
              onTap: controller.handleDownloadCurrentTab,
              isLoading: isLoading,
              isDisabled: isDisabled,
              text: buttonText,
            );
          }),
        ),
        SizedBox(width: 10.w),
        Expanded(
          flex: 56,
          child: GenericActionButton.interpretation(
            text: "Xem tương hợp",
            iconAsset: 'assets/icons/matxem.png',
            onTap: controller.overviewCompatibility,
          ),
        ),
      ],
    );
  }

  Widget _buildOverview() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: Text(
            'TỔNG QUAN LÁ SỐ',
            style: TextStyle(
              fontSize: 20.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        SizedBox(height: 16.h),

        RichText(
          text: TextSpan(
            style: TextStyle(
              fontSize: 18.sp,
              color: Colors.black,
              height: 1.5,
              fontWeight: FontWeight.w500,
            ),
            children: [
              TextSpan(
                text: "Tính cách: ",
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              TextSpan(
                text:
                    "Trong lá số của đương số, sự kết hợp độc đáo của các yếu tố tạo nên một bức tranh tính cách và vận mệnh đầy chiều sâu. Đặc biệt, tam hợp mệnh của đương số hội tụ ",
              ),
              TextSpan(
                text: "Âm Dương Lương",
                style: TextStyle(color: Color(0XFF3538CD)),
              ),
              TextSpan(
                text:
                    ", một tổ hợp mang ý nghĩa sâu sắc về tài lộc, công danh và phúc thiện. Đây là những người được cho là nắm giữ hồn khí của ",
              ),
              TextSpan(
                text: "Thái Âm",
                style: TextStyle(color: Color(0XFF3538CD)),
              ),
              TextSpan(text: " (tiền tài, của cải), khí Quý của "),
              TextSpan(
                text: "Thái Dương",
                style: TextStyle(color: Color(0XFF3538CD)),
              ),
              TextSpan(
                text:
                    " (công danh, đường quan lộ) và thiện khí của Thiên Lương (phúc đức, lòng thiện lương), từ đó hội tụ đủ cả ba yếu tố quan trọng này trong cuộc đời.\n\n",
              ),

              TextSpan(
                text: "Tiềm năng: ",
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              TextSpan(
                text:
                    "Với sự hiện diện của tam hợp Âm Dương Lương, đương số thường được nhìn nhận là thuộc tầng lớp cao trong xã hội, có khả năng chi phối, kiến thiết và quản lý các nguồn tài chính, vật chất quan trọng. Điều này không chỉ thể hiện ở năng lực bẩm sinh mà còn ở những cơ hội may mắn thường xuyên đến với đương số trong cuộc sống, giúp họ dễ dàng đạt được những thành tựu đáng kể.",
              ),
            ],
          ),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:tu_vi_dau_so/app/core/widgets/premium_locked_content.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/controllers/premium_controller.dart';
import '../../../core/widgets/custom_back_button.dart';
import '../../../core/widgets/premium_usage_locked_content.dart';
import '../../../routes/app_pages.dart';
import '../controllers/horoscope_palace_detail_controller.dart';
import '../widgets/palace_card.dart';
import '../../horoscope_interpretation/widgets/horoscope_chart_icon.dart';

class HoroscopePalaceDetailView extends GetView<HoroscopePalaceDetailController> {
  const HoroscopePalaceDetailView({super.key});

  /// Get premium controller instance
  PremiumController get _premiumController {
    try {
      return PremiumController.instance;
    } catch (e) {
      // If controller not found, try to get it normally
      return Get.find<PremiumController>();
    }
  }

  /// Check if user has premium access (now reactive)
  bool get _hasPremiumAccess {
    try {
      // First check if isPremiumAccess is explicitly set from arguments
      // This handles the case where user has used premium specifically for this sheet
      if (controller.isPremiumAccessSet.value) {
        return controller.isPremiumAccess.value;
      }

      // If not explicitly set, check general premium status
      final premiumController = _premiumController;
      return premiumController.hasPremiumLifetime || premiumController.horoscopeSheetsCount > 0;
    } catch (e) {
      debugPrint('❌ Error accessing premium controller, falling back to storage service: $e');
      // Fallback to storage service if reactive controller fails
      if (controller.isPremiumAccessSet.value) {
        return controller.isPremiumAccess.value;
      }
      return StorageService.hasPremiumLifetime || StorageService.horoscopeSheetsCount > 0;
    }
  }

  /// Check if current page should show locked content for free users (now reactive)
  bool get _shouldShowLockedContent {
    if (_hasPremiumAccess) return false;

    final currentPage = controller.currentPage.value;
    // All pages (1-15) are premium content now (no free overview)
    return currentPage >= 1;
  }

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
          'Luận Giải Lá Số',
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontWeight.w700,
            color: Colors.white,
            fontFamily: 'SVN-Gilroy',
          ),
        ),
        centerTitle: true,
        actions: const [
          HoroscopeChartIcon(),
        ],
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
                        padding: EdgeInsets.only(
                          left: 14.w,
                          right: 14.w,
                          top: 6.h,
                          bottom: 20.h,
                        ),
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

    if (controller.currentPage.value >= 1 && controller.currentPage.value <= 12) {
      // Palace pages (1-12) - Use PalaceCard widget
      widgets.add(PalaceCard(controller: controller));
      widgets.add(SizedBox(height: 16.h));
    }

    // Add interpretation section
    widgets.add(_buildInterpretationSection());

    return Column(children: widgets);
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
                    fontFamily: 'SVN-Gilroy',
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
                  fontSize: 18.sp,
                  color: Colors.grey[600],
                  fontFamily: 'SVN-Gilroy',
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
                    fontFamily: 'SVN-Gilroy',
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
              fontFamily: 'SVN-Gilroy',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessContent() {
    // Check if content should be locked for free users
    if (_shouldShowLockedContent) {
      final remainingSheets = _premiumController.horoscopeSheetsCount;
      if (remainingSheets > 0) {
        return PremiumUsageLockedContent(
          previewText: _getPreviewText(),
          remainingSheets: remainingSheets,
          isLoading: controller.isUnlockingPremium.value,
          onUseTap: controller.unlockPremiumForSheet,
          onUpgradeTap: _navigateToPremium,
        );
      }
      return PremiumLockedContent(
        previewText: _getPreviewText(),
        onUpgradeTap: _navigateToPremium,
      );
    }

    return MarkdownBody(
      data: controller.interpretationContent.value,
      styleSheet: MarkdownStyleSheet(
        p: TextStyle(
          fontSize: 18.sp,
          color: const Color(0xFF2E2E2E),
          height: 1.6,
          fontFamily: 'SVN-Gilroy',
        ),
        h1: TextStyle(
          fontSize: 19.sp,
          fontWeight: FontWeight.w700,
          color: const Color(0xFF2E2E2E),
          fontFamily: 'SVN-Gilroy',
          height: 1.4,
        ),
        h2: TextStyle(
          fontSize: 19.sp,
          fontWeight: FontWeight.w600,
          color: const Color(0xFF2E2E2E),
          fontFamily: 'SVN-Gilroy',
          height: 1.4,
        ),
        h3: TextStyle(
          fontSize: 19.sp,
          fontWeight: FontWeight.w600,
          color: const Color(0xFF2E2E2E),
          fontFamily: 'SVN-Gilroy',
          height: 1.4,
        ),
        strong: TextStyle(
          fontSize: 18.sp,
          fontWeight: FontWeight.w700,
          color: const Color(0xFF2E2E2E),
          fontFamily: 'SVN-Gilroy',
        ),
        em: TextStyle(
          fontSize: 18.sp,
          fontStyle: FontStyle.italic,
          color: const Color(0xFF2E2E2E),
          fontFamily: 'SVN-Gilroy',
        ),
        blockSpacing: 12.h,
        listBullet: TextStyle(
          fontSize: 18.sp,
          color: const Color(0xFF6172F3),
          fontWeight: FontWeight.w600,
        ),
        listIndent: 16.w,
      ),
      selectable: true,
    );
  }


  /// Get preview text based on current page
  String _getPreviewText() {
    final currentPage = controller.currentPage.value;

    switch (currentPage) {
      case 1:
        return 'Cung Mệnh là nền tảng cốt lõi của lá số tử vi, phản ánh bản chất, khí chất và tiềm năng bẩm sinh – “gốc rễ” hình thành nên con người bạn từ khi sinh ra.';
      case 2:
        return 'Phản ánh mối quan hệ với anh chị em và những người thân thiết như huynh đệ, mức độ gắn bó và hỗ trợ lẫn nhau.';
      case 3:
        return 'Phản ánh đời sống tinh thần, lý tưởng sống và nền tảng phúc đức tổ tiên, cùng sự gắn kết trong dòng họ.';
      case 4:
        return 'Cung Tài Bạch phản ánh năng lực kiếm tiền, cách quản lý và sử dụng tài chính, đồng thời cho thấy quan điểm của bạn đối với tiền bạc và giá trị vật chất.';
      case 5:
        return 'Cung Quan Lộc phản ánh con đường học tập, sự nghiệp, năng lực chuyên môn và thái độ làm việc, giúp định hướng nghề nghiệp và con đường phát triển trong công việc.';
      case 6:
        return 'Phản ánh sức khỏe thể chất, đời sống nội tâm, những điểm yếu tiềm ẩn và rủi ro trong cuộc sống.';
      case 7:
        return 'Phản ánh hôn nhân, người bạn đời và quan điểm của bạn về tình yêu, sự gắn bó và đồng hành.';
      case 8:
        return 'Cung Phụ Mẫu phản ánh mối quan hệ với cha mẹ và các bậc trưởng bối, cũng như ảnh hưởng của họ đến cuộc đời, tính cách và con đường trưởng thành của bạn.';
      case 9:
        return 'Thể hiện vấn đề con cái, mối quan hệ với con, người dưới cấp và các “dự án tinh thần” bạn tạo ra.';
      case 10:
        return 'Phản ánh nhà cửa, bất động sản, môi trường sống và sự ổn định gia đạo của bạn.';
      case 11:
        return 'Phản ánh các mối quan hệ xã hội như bạn bè, đồng nghiệp, người dưới quyền và cách bạn xây dựng uy tín, duy trì sự gắn kết.';
      case 12:
        return 'Thể hiện hình ảnh, thái độ và mức độ thuận lợi của bạn khi bước ra xã hội, cũng như khả năng đi xa và vị thế bên ngoài.';
      case 13:
        return 'Tiểu vận năm ${DateTime.now().year} của bạn mang những ảnh hưởng tích cực đến cuộc sống. Đây là thời điểm thuận lợi để...';
      case 14:
        return 'Đại vận 10 năm tới sẽ mang lại những cơ hội lớn cho sự phát triển của bạn. Giai đoạn này đặc biệt thuận lợi cho việc...';
      case 15:
        return 'Dựa trên phân tích tổng thể lá số của bạn, những lời khuyên hữu ích để tận dụng tối đa những điểm mạnh và khắc phục...';
      default:
        return 'Nội dung chi tiết của phần này sẽ giúp bạn hiểu rõ hơn về các khía cạnh quan trọng trong cuộc đời và tương lai của mình...';
    }
  }

  /// Navigate to premium upgrade page
  Future<void> _navigateToPremium() async {
    try {
      final result = await Get.toNamed(Routes.PREMIUM_UPGRADE, arguments: {
        'source': 'palace_detail_lock'
      });
      if (result == true) {
        // ✅ After successful premium purchase, start auto interpretation without asking
        debugPrint('🎉 [PREMIUM SUCCESS] Premium purchase successful - starting auto interpretation...');
        controller.isPremiumAccessSet.value = true;
        controller.isPremiumAccess.value = true;

        // ✅ Start parallel loading of all 15 pages immediately
        await controller.startParallelContentGeneration();
      }
    } catch (e) {
      debugPrint('❌ Navigation to premium failed: $e');
    }
  }

  Widget _buildCustomBottomNavigation(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Container(
      width: double.infinity,
      height: 80.h + bottomPadding,
      padding: EdgeInsets.only(
        left: 12.w,
        right: 12.w,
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
                    '${controller.currentPage.value.toString().padLeft(2, '0')}/15',
                    style: TextStyle(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                      height: 1.0,
                      fontFamily: 'SVN-Gilroy',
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

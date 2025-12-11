import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/controllers/premium_controller.dart';
import '../../../core/widgets/custom_back_button.dart';
import '../../../core/widgets/active_sheet_card.dart';
import '../../../routes/app_pages.dart';
import '../controllers/horoscope_palace_detail_controller.dart';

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
      // Use reactive controller for real-time premium status
      final controller = _premiumController;
      return controller.hasPremiumLifetime || controller.horoscopeSheetsCount > 0;
    } catch (e) {
      print('❌ Error accessing premium controller, falling back to storage service: $e');
      // Fallback to storage service if reactive controller fails
      return StorageService.hasPremiumLifetime || StorageService.horoscopeSheetsCount > 0;
    }
  }

  /// Check if current page should show locked content for free users (now reactive)
  bool get _shouldShowLockedContent {
    if (_hasPremiumAccess) return false;

    final currentPage = controller.currentPage.value;
    // Page 1 is overview (free), pages 2-16 are premium content
    return currentPage >= 2;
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
    // Check if content should be locked for free users
    if (_shouldShowLockedContent) {
      return _buildLockedContent();
    }

    return Text(
      controller.interpretationContent.value,
      style: TextStyle(
        fontSize: 16.sp,
        color: const Color(0xFF2E2E2E),
        height: 1.6,
      ),
    );
  }

  /// Build locked content for premium features
  Widget _buildLockedContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Preview text with ellipsis
        Text(
          _getPreviewText(),
          style: TextStyle(
            fontSize: 16.sp,
            color: const Color(0xFF2E2E2E),
            height: 1.6,
          ),
        ),


        // Premium upgrade container
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(20.w),
          child: Column(
            children: [
              // Crown icon
              SizedBox(
                child: Center(
                  child: Transform.rotate(
                    angle: -0.2, // Rotate slightly to make it straighter
                    child: Image.asset(
                      'assets/images/vohan.png',
                      width: 92.w,
                    ),
                  ),
                ),
              ),
              Text(
                'Gói Premium',
                style: TextStyle(
                  fontSize: 24.sp,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF2D3282),
                ),
              ),

              SizedBox(height: 8.h),

              Text(
                'Nâng cấp tài khoản lên Premium để xem nội dung chi tiết các cung và xem thêm tiểu vận, đại vận, lời khuyên cho bạn.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 17.sp,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFF434343),
                ),
              ),

              SizedBox(height: 20.h),

              Container(
                width: double.infinity,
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
                  ),
                  borderRadius: BorderRadius.circular(23.r),
                ),
                padding: EdgeInsets.all(2.w), // Border width
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: const Color(0xFF6172F3),
                    borderRadius: BorderRadius.circular(22.r), // Inner radius = outer - border
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: _navigateToPremium,
                      borderRadius: BorderRadius.circular(22.r),
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 12.h),
                        child: Center(
                          child: Text(
                            'ĐĂNG KÝ NGAY',
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Get preview text based on current page
  String _getPreviewText() {
    final currentPage = controller.currentPage.value;

    switch (currentPage) {
      case 2:
        return 'Bạn sinh năm Ký Tỵ (1989), mệnh Đại Lâm Mộc, thuộc Âm Nam, an mệnh tại Tỵ, cục Thủy Nhị Cục. Mệnh Mộc sinh Thủy Cục, nên cuộc đời bạn có....';
      case 3:
        return 'Cung Huynh Đệ của bạn có sao Thiên Cơ và Cự Môn chiếu vào. Điều này cho thấy mối quan hệ với anh chị em ruột và bạn bè thân thiết của bạn...';
      case 4:
        return 'Cung Phúc Đức được chiếu bởi các sao cát tinh, cho thấy bạn có phúc phần tốt trong cuộc sống. Bạn thường được hưởng những điều may mắn...';
      case 5:
        return 'Cung Tài Bạch của bạn có những yếu tố tích cực, cho thấy khả năng tích lũy tài sản và quản lý tài chính của bạn khá tốt...';
      case 6:
        return 'Cung Quan Lộc phản ánh sự nghiệp và địa vị xã hội của bạn. Với những sao tốt chiếu vào, bạn có cơ hội thăng tiến trong công việc...';
      case 7:
        return 'Cung Tật Ách liên quan đến sức khỏe và những khó khăn trong cuộc sống. Cần chú ý đến việc chăm sóc sức khỏe và phòng tránh bệnh tật...';
      case 8:
        return 'Cung Phu Thê phản ánh mối quan hệ vợ chồng và tình cảm của bạn. Những yếu tố trong cung này cho thấy tình duyên và hôn nhân...';
      case 9:
        return 'Cung Phụ Mẫu thể hiện mối quan hệ với cha mẹ và những người lớn tuổi. Sự ảnh hưởng của gia đình đến cuộc đời bạn rất quan trọng...';
      case 10:
        return 'Cung Tử Tức liên quan đến con cái và thế hệ sau của bạn. Những yếu tố trong cung này cho biết về tương lai của con em và mối quan hệ...';
      case 11:
        return 'Cung Điền Trạch phản ánh tài sản bất động sản và môi trường sống của bạn. Khả năng sở hữu nhà đất và điều kiện sinh sống...';
      case 12:
        return 'Cung Nô Bộc thể hiện mối quan hệ với cấp dưới, nhân viên và những người phục vụ. Khả năng lãnh đạo và quản lý con người...';
      case 13:
        return 'Cung Thiên Di liên quan đến việc di chuyển, du lịch và thay đổi môi trường sống. Những cơ hội từ việc di chuyển nơi ở...';
      case 14:
        return 'Tiểu vận năm ${DateTime.now().year} của bạn mang những ảnh hưởng tích cực đến cuộc sống. Đây là thời điểm thuận lợi để...';
      case 15:
        return 'Đại vận 10 năm tới sẽ mang lại những cơ hội lớn cho sự phát triển của bạn. Giai đoạn này đặc biệt thuận lợi cho việc...';
      case 16:
        return 'Dựa trên phân tích tổng thể lá số của bạn, những lời khuyên hữu ích để tận dụng tối đa những điểm mạnh và khắc phục...';
      default:
        return 'Nội dung chi tiết của phần này sẽ giúp bạn hiểu rõ hơn về các khía cạnh quan trọng trong cuộc đời và tương lai của mình...';
    }
  }

  /// Navigate to premium upgrade page
  void _navigateToPremium() {
    try {
      Get.toNamed(Routes.PREMIUM_UPGRADE, arguments: {
        'source': 'palace_detail_lock'
      });
    } catch (e) {
      print('❌ Navigation to premium failed: $e');
    }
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
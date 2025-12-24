import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/pattern_background.dart';
import '../../../core/widgets/custom_back_button.dart';
import '../../../core/widgets/zoomable_horoscope_dialog.dart';
import '../../../core/widgets/scroll_to_top_button.dart';
import '../../../core/widgets/horoscope_share_button.dart';
import '../../../core/models/horoscope_api_models.dart';
import '../controllers/horoscope_detail_controller.dart';
import '../widgets/horoscope_chart_widget.dart';
import '../widgets/download_horoscope_button.dart';
import '../widgets/interpretation_button.dart';

class HoroscopeDetailView extends GetView<HoroscopeDetailController> {
  const HoroscopeDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    // ScrollController for managing scroll position
    final ScrollController scrollController = ScrollController();
    final RxBool showScrollToTop = false.obs;

    // Listen to scroll changes
    void onScroll() {
      showScrollToTop.value = scrollController.offset > 200;
    }

    scrollController.addListener(onScroll);

    // Scroll to top method
    void scrollToTop() {
      scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeOutCubic,
      );
    }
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
            onTap: controller.navigateBackToResult,
          ),
        ),
        title: Text(
          'Tạo Lá Số Tử Vi',
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        actions: [
          // Share button using reusable widget
          Padding(
            padding: EdgeInsets.only(right: 16.w),
            child: Obx(() => HoroscopeShareButton(
              localImagePath: controller.localImagePath.value.isEmpty ? null : controller.localImagePath.value,
              imageUrl: controller.imageUrl.value.isEmpty ? null : controller.imageUrl.value,
              title: 'Tử vi tổng quan - ${controller.name.value}',
              birthDate: controller.birthDate.value != null
                  ? '${controller.birthDate.value!.day}/${controller.birthDate.value!.month}/${controller.birthDate.value!.year}'
                  : null,
              birthHour: controller.birthHour.value.isNotEmpty ? controller.birthHour.value : null,
            )),
          ),
        ],
      ),
      body: ClipRect(
        child: Stack(
          children: [
            // Background
            PatternBackground.eventCountdown(),

            // Main content
            Positioned(
              top: 110.h, // Position below AppBar
              left: 0,
              right: 0,
              bottom: 0, // Extend to bottom of screen
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(16.r),
                    topRight: Radius.circular(16.r),
                  ),
                ),
                child: SingleChildScrollView(
                  controller: scrollController,
                  child: Column(
                    children: [
                        SizedBox(height: 20.h),

                        // Horoscope Chart
                        HoroscopeChartWidget(
                          onTap: () => _showZoomDialog(context),
                          aspectRatio: 0.71,
                        ),
                      

                        SizedBox(height: 20.h),

                        // Action buttons
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16.w),
                          child: Row(
                            children: [
                              // Download button
                              Expanded(
                                child: DownloadHoroscopeButton(),
                              ),

                              SizedBox(width: 12.w),

                              // View interpretation button
                              Expanded(
                                child: InterpretationButton(),
                              ),
                            ],
                          ),
                        ),

                        SizedBox(height: 20.h),

                        // Tổng quan section
                        _buildOverviewSection(),

                        // Extra padding to avoid scroll-to-top button overlapping content
                        SizedBox(height: 40.h),

                      ],
                    ),
                  ),
                ),
              ),

            // Scroll to top button
            ScrollToTopButton(
              show: showScrollToTop,
              onTap: scrollToTop,
            ),

          ],
        ),
      ),
    );
  }

  /// Build overview section
  Widget _buildOverviewSection() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: _OverviewContentWidget(
        controller: controller,
      ),
    );
  }


  /// Show zoom dialog using reusable widget
  void _showZoomDialog(BuildContext context) {
    // Create horoscope item for zoom dialog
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

    ZoomableHoroscopeDialog.show(
      context: context,
      localImagePath: controller.localImagePath.value.isEmpty ? null : controller.localImagePath.value,
      cachedImageUrl: controller.imageUrl.value.isEmpty ? null : controller.imageUrl.value,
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
                controller.imageError.value.isEmpty
                    ? 'Không thể hiển thị ảnh'
                    : controller.imageError.value,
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
}

/// Separate StatefulWidget for Overview content to prevent entire body rebuild
class _OverviewContentWidget extends StatefulWidget {
  final HoroscopeDetailController controller;

  const _OverviewContentWidget({
    required this.controller,
  });

  @override
  State<_OverviewContentWidget> createState() => _OverviewContentWidgetState();
}

class _OverviewContentWidgetState extends State<_OverviewContentWidget> {
  bool _isLoadingOverview = true;
  String? _overviewContent;
  String? _overviewError;

  @override
  void initState() {
    super.initState();
    _loadOverviewContent();
  }

  /// Load Tổng quan content (simulated for now)
  Future<void> _loadOverviewContent({bool forceRefresh = false}) async {
    await Future.delayed(const Duration(seconds: 1)); // Simulate loading

    if (mounted) {
      setState(() {
        _isLoadingOverview = false;
        _overviewContent = '''
**Thông tin cơ bản:**
- Họ tên: ${widget.controller.name.value}
- Giới tính: ${widget.controller.gender.value}
- Năm xem: ${widget.controller.viewYear.value}

**Tử vi tổng quan:**

Dựa trên thông tin sinh của bạn, lá số tử vi cho thấy những đặc điểm chính sau:

**Cung Mệnh:** Thể hiện tính cách, khí chất bẩm sinh và vận mệnh tổng quát trong đời.

**Cung Thân:** Phản ánh sức khỏe, thể trạng và những yếu tố ảnh hưởng đến cơ thể.

**Phân tích chi tiết:**

Người sinh vào ${widget.controller.birthHour.value} thường có những đặc điểm riêng biệt về tính cách và vận mệnh. Năm ${widget.controller.viewYear.value} sẽ mang lại những cơ hội và thách thức mới trong cuộc sống.

**Lời khuyên:**
- Nên tận dụng những cơ hội tốt trong năm
- Chú ý chăm sóc sức khỏe
- Duy trì mối quan hệ tốt với người xung quanh
        ''';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Title - centered
        Text(
          'TỔNG QUAN LÁ SỐ',
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontWeight.w700,
            color: Colors.black,
          ),
          textAlign: TextAlign.center,
        ),

        SizedBox(height: 16.h),

        // Content
        _buildOverviewContent(),

        SizedBox(height: 32.h),
      ],
    );
  }

  /// Build overview content based on loading state
  Widget _buildOverviewContent() {
    if (_isLoadingOverview) {
      // Loading state with simple animation
      return Container(
        padding: EdgeInsets.all(20.w),
        child: Column(
          children: [
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
            ),
            SizedBox(height: 16.h),
            Text(
              'Đang phân tích lá số...',
              style: TextStyle(
                fontSize: 16.sp,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      );
    } else if (_overviewError != null) {
      // Error state
      return Container(
        padding: EdgeInsets.all(20.w),
        decoration: BoxDecoration(
          color: Colors.red[50],
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: Colors.red[200]!),
        ),
        child: Column(
          children: [
            Icon(
              Icons.error_outline,
              color: Colors.red[600],
              size: 32.sp,
            ),
            SizedBox(height: 8.h),
            Text(
              _overviewError!,
              style: TextStyle(
                fontSize: 16.sp,
                color: Colors.red[700],
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 12.h),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _isLoadingOverview = true;
                  _overviewError = null;
                });
                _loadOverviewContent(forceRefresh: true);
              },
              child: Text('Thử lại'),
            ),
          ],
        ),
      );
    } else if (_overviewContent != null) {
      // Success state - show markdown content
      return Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: Colors.grey[50],
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: Colors.grey[200]!),
        ),
        child: _buildMarkdownContent(_overviewContent!),
      );
    } else {
      // Empty state
      return Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Text(
          'Không có nội dung tổng quan',
          style: TextStyle(
            fontSize: 16.sp,
            color: Colors.grey.shade600,
          ),
          textAlign: TextAlign.center,
        ),
      );
    }
  }

  /// Build markdown content (simplified markdown parsing)
  Widget _buildMarkdownContent(String content) {
    final lines = content.split('\n');
    final widgets = <Widget>[];

    for (final line in lines) {
      if (line.trim().isEmpty) {
        widgets.add(SizedBox(height: 8.h));
        continue;
      }

      if (line.startsWith('**') && line.endsWith('**')) {
        // Bold text
        final text = line.substring(2, line.length - 2);
        widgets.add(Padding(
          padding: EdgeInsets.symmetric(vertical: 4.h),
          child: Text(
            text,
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF1A1A1A),
            ),
          ),
        ));
      } else if (line.startsWith('- ')) {
        // Bullet point
        final text = line.substring(2);
        widgets.add(Padding(
          padding: EdgeInsets.symmetric(vertical: 2.h),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 6.w,
                height: 6.w,
                margin: EdgeInsets.only(top: 6.h, right: 8.w),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
              ),
              Expanded(
                child: Text(
                  text,
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF2E2E2E),
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ));
      } else {
        // Regular text
        widgets.add(Padding(
          padding: EdgeInsets.symmetric(vertical: 2.h),
          child: Text(
            line,
            style: TextStyle(
              fontSize: 15.sp,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF2E2E2E),
              height: 1.5,
            ),
          ),
        ));
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: widgets,
    );
  }
}

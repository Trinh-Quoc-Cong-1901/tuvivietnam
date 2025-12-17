import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/pattern_background.dart';
import '../../../core/widgets/custom_back_button.dart';
import '../../../core/widgets/horoscope_image_widget.dart';
import '../../../core/models/horoscope_api_models.dart';
import '../controllers/horoscope_detail_controller.dart';

class HoroscopeDetailView extends GetView<HoroscopeDetailController> {
  const HoroscopeDetailView({super.key});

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
            onTap: Get.back,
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
                  child: Column(
                    children: [
                        SizedBox(height: 20.h),

                        // Horoscope Chart
                        Container(
                          margin: EdgeInsets.symmetric(horizontal: 16.w),
                          padding: EdgeInsets.all(3.w),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12.r),
                            gradient: const LinearGradient(
                              colors: [
                                Color(0xFFDCE8FD),
                                Color(0xFFB7D3FF),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.1),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10.r),
                            child: GestureDetector(
                              onTap: () => _showZoomOverlay(context),
                              child: Container(
                                width: double.infinity,
                                height: 510.h,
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
                                      height: 510.h,
                                      fit: BoxFit.contain,
                                      errorWidget: (context) => Container(
                                        height: 510.h,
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

                        SizedBox(height: 20.h),

                        // Action buttons
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16.w),
                          child: Row(
                            children: [
                              // Download button
                              Expanded(
                                child: Obx(() => Container(
                                  height: 50.h,
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: AppColors.primary,
                                      width: 2.w,
                                    ),
                                    borderRadius: BorderRadius.circular(18.r),
                                    color: Colors.white,
                                  ),
                                  child: Material(
                                    color: Colors.transparent,
                                    child: InkWell(
                                      onTap: controller.isDownloading.value
                                          ? null
                                          : controller.handleDownload,
                                      borderRadius: BorderRadius.circular(18.r),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          if (controller.isDownloading.value)
                                            SizedBox(
                                              width: 20.sp,
                                              height: 20.sp,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2.w,
                                                valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                                              ),
                                            )
                                          else
                                            Icon(
                                              Icons.download_outlined,
                                              size: 20.sp,
                                              color:  Color(0xFF3538CD),
                                            ),
                                          SizedBox(width: 8.w),
                                          Text(
                                            controller.isDownloading.value
                                                ? 'Đang tải...'
                                                : 'Tải lá số',
                                            style: TextStyle(
                                              fontSize: 18.sp,
                                              fontWeight: FontWeight.w600,
                                              color: controller.isDownloading.value
                                                  ? AppColors.primary.withValues(alpha: 0.6)
                                                  : Color(0xFF3538CD),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                )),
                              ),

                              SizedBox(width: 12.w),

                              // View interpretation button
                              Expanded(
                                child: Container(
                                  height: 50.h,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF6172F3),
                                    borderRadius: BorderRadius.circular(18.r),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(alpha: 0.15),
                                        blurRadius: 8,
                                        offset: const Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                  child: Material(
                                    color: Colors.transparent,
                                    child: InkWell(
                                      onTap: controller.navigateToInterpretation,
                                      borderRadius: BorderRadius.circular(18.r),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.visibility_outlined,
                                            color: Colors.white,
                                            size: 20.sp,
                                          ),
                                          SizedBox(width: 8.w),
                                          Text(
                                            'Xem luận giải',
                                            style: TextStyle(
                                              fontSize: 18.sp,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        SizedBox(height: 20.h),

                        // Tổng quan section
                        _buildOverviewSection(),

                      ],
                    ),
                  ),
                ),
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

  /// Handle share button tap
  void _handleShareTap() async {
    // Implement share functionality
    Get.snackbar(
      'Chia sẻ',
      'Tính năng chia sẻ đang được phát triển',
      snackPosition: SnackPosition.TOP,
    );
  }

  /// Show zoom overlay with interactive viewer
  void _showZoomOverlay(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black87,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.zero,
        child: Stack(
          children: [
            // Dismissible area - tap outside to close
            GestureDetector(
              onTap: () => Navigator.of(context).pop(),
              child: Container(
                width: double.infinity,
                height: double.infinity,
                color: Colors.transparent,
              ),
            ),
            // Zoomable placeholder
            Center(
              child: Container(
                width: MediaQuery.of(context).size.width,
                height: MediaQuery.of(context).size.height * 0.8,
                child: InteractiveViewer(
                  minScale: 0.5,
                  maxScale: 5.0,
                  child: Container(
                    width: MediaQuery.of(context).size.width,
                    height: MediaQuery.of(context).size.height * 0.8,
                    color: Colors.white,
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 120.w,
                            height: 120.w,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.primary.withValues(alpha: 0.1),
                            ),
                            child: Icon(
                              Icons.auto_awesome,
                              size: 60.sp,
                              color: AppColors.primary,
                            ),
                          ),
                          SizedBox(height: 24.h),
                          Text(
                            'Lá số tử vi chi tiết',
                            style: TextStyle(
                              fontSize: 24.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          SizedBox(height: 8.h),
                          Obx(() => Text(
                            controller.name.value,
                            style: TextStyle(
                              fontSize: 18.sp,
                              color: AppColors.textSecondary,
                            ),
                          )),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // Close button
            Positioned(
              top: 50,
              right: 20,
              child: GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Icon(
                    Icons.close,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
              ),
            ),
            // Instructions text
            Positioned(
              bottom: 80,
              left: 0,
              right: 0,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
                child: Text(
                  'Chạm và kéo để phóng to/thu nhỏ lá số',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.8),
                    fontSize: 18.sp,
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
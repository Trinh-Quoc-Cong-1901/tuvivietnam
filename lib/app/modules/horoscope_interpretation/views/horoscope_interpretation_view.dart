import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/custom_back_button.dart';
import '../../../core/widgets/pattern_background.dart';
import '../controllers/horoscope_interpretation_controller.dart';
import '../widgets/fortune_card.dart';
import '../widgets/advice_card.dart';

class HoroscopeInterpretationView extends GetView<HoroscopeInterpretationController> {
  const HoroscopeInterpretationView({super.key});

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
        title: Obx(() => Text(
          controller.name.value.isEmpty ? 'Tổng quan' : controller.name.value,
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        )),
        centerTitle: true,
      ),
      body: ClipRect(
        child: Stack(
          children: [
            // Background
            PatternBackground.eventCountdown(),

            // Main content
            Positioned(
              top: 110.h,
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(32.r),
                    topRight: Radius.circular(32.r),
                  ),
                ),
                child: SingleChildScrollView(
                  padding: EdgeInsets.only(
                    left: 20.w,
                    right: 20.w,
                    top: 20.w,
                    bottom: 20.w + MediaQuery.of(context).padding.bottom,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 20.h),

                      // Overview button
                      _buildOverviewButton(),

                      SizedBox(height: 30.h),

                      // Nội Vận Section
                      _buildDestinySection(
                        title: "Nội Vận",
                        palaces: _getInnerPalaces(),
                      ),

                      SizedBox(height: 30.h),

                      // Ngoại Vận Section
                      _buildDestinySection(
                        title: "Ngoại Vận",
                        palaces: _getOuterPalaces(),
                      ),

                      SizedBox(height: 30.h),

                      // Bottom sections (Lời khuyên, Tiểu vận, Đại vận)
                      _buildBottomSections(),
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

  Widget _buildDestinySection({
    required String title,
    required List<PalaceInfo> palaces,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section title with horizontal lines
        Row(
          children: [
            Expanded(
              child: Container(
                height: 1.h,
                color: Colors.grey[300],
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 24.sp,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF223686),
                ),
              ),
            ),
            Expanded(
              child: Container(
                height: 1.h,
                color: Colors.grey[300],
              ),
            ),
          ],
        ),

        SizedBox(height: 16.h),

        // Palace grid
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12.w,
            mainAxisSpacing: 12.h,
            childAspectRatio: 1.1,
          ),
          itemCount: palaces.length,
          itemBuilder: (context, index) {
            final palace = palaces[index];
            return _buildPalaceCard(palace);
          },
        ),
      ],
    );
  }

  Widget _buildPalaceCard(PalaceInfo palace) {
    return GestureDetector(
      onTap: () => _navigateToPalaceDetail(palace),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            // Image section
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      palace.backgroundColor,
                      palace.backgroundColor.withValues(alpha: 0.7),
                    ],
                  ),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(16.r),
                    topRight: Radius.circular(16.r),
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(16.r),
                    topRight: Radius.circular(16.r),
                  ),
                  child: Image.asset(
                    palace.imagePath,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              palace.backgroundColor,
                              palace.backgroundColor.withValues(alpha: 0.7),
                            ],
                          ),
                        ),
                        child: Center(
                          child: Icon(
                            Icons.image,
                            size: 40.sp,
                            color: Colors.grey[400],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),

            // Text section
            Container(
              width: double.infinity,
              constraints: BoxConstraints(
                minHeight: 50.h,
              ),
              padding: EdgeInsets.all(8.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    palace.name,
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF2E2E2E),
                    ),
                    textAlign: TextAlign.left,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    palace.description,
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF666666),
                    ),
                    textAlign: TextAlign.left,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOverviewButton() {
    return Container(
      width: double.infinity,
      height: 56.h,
      decoration: BoxDecoration(
        color: const Color(0xFFFEFBE8), // Light yellow background
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(
          color: const Color(0xFFEAA907), // Golden border
          width: 2.w,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: () => controller.navigateToPalaceDetail(
          pageNumber: 1,
          palaceName: 'Tổng quan',
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28.r),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.visibility,
              size: 22.sp,
              color: const Color(0xFF542C0D), // Brown color
            ),
            SizedBox(width: 8.w),
            Text(
              'Xem Tổng Quan',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF542C0D), // Brown color
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomSections() {
    return Column(
      children: [
        // Top row: Đại vận và Tiểu vận
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 2.w),
          child: Row(
            children: [
              // Đại vận
              Expanded(
                child: FortuneCard(
                  title: 'Đại vận',
                  subtitle: '10 năm',
                  imagePath: 'assets/images/lasotuvi/daivan.png',
                  gradientColors: const [Color(0xFFFFFFFF), Color(0xFFFDF7C3)],
                  onTap: () => controller.navigateToPalaceDetail(
                    pageNumber: 15,
                    palaceName: 'Đại Vận',
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              // Tiểu vận
              Expanded(
                child: FortuneCard(
                  title: 'Tiểu vận',
                  subtitle: 'Năm ${DateTime.now().year}',
                  imagePath: 'assets/images/lasotuvi/tieuvan.png',
                  gradientColors: const [Color(0xFFFFFFFF), Color(0xFFC7D7FE)],
                  onTap: () => controller.navigateToPalaceDetail(
                    pageNumber: 14,
                    palaceName: 'Tiểu Vận',
                  ),
                ),
              ),
            ],
          ),
        ),

        SizedBox(height: 16.h),

        // Bottom: Lời khuyên card
        AdviceCard(
          title: 'Lời khuyên',
          subtitle: '"Những lời khuyên giúp hai bạn hiểu nhau hơn và giữ được sự hòa hợp." ',
          icon: Icons.check,
          buttonText: 'Xem ngay',
          onTap: () => controller.navigateToPalaceDetail(
            pageNumber: 16,
            palaceName: 'Lời Khuyên',
          ),
        ),
      ],
    );
  }


  void _navigateToPalaceDetail(PalaceInfo palace) {
    // Map palace name to page number
    final nameToPageMap = {
      'Cung Mệnh': 2,
      'Cung Huynh Đệ': 3,
      'Cung Phúc Đức': 4,
      'Cung Tài Bạch': 5,
      'Cung Quan Lộc': 6,
      'Cung Tật Ách': 7,
      'Cung Phu Thê': 8,
      'Cung Phụ Mẫu': 9,
      'Cung Tử Tức': 10,
      'Cung Điền Trạch': 11,
      'Cung Nô Bộc': 12,
      'Cung Thiên Di': 13,
    };

    final pageNumber = nameToPageMap[palace.name] ?? 1;
    controller.navigateToPalaceDetail(
      pageNumber: pageNumber,
      palaceName: palace.name,
    );
  }

  List<PalaceInfo> _getInnerPalaces() {
    return [
      PalaceInfo(
        name: 'Cung Mệnh',
        description: 'Thiên Lương',
        imagePath: 'assets/images/lasotuvi/cungmenh.png',
        backgroundColor: const Color(0xFFFFE0E0),
      ),
      PalaceInfo(
        name: 'Cung Huynh Đệ',
        description: 'Thiên Cơ, Cự Môn',
        imagePath: 'assets/images/lasotuvi/cunghuynhde.png',
        backgroundColor: const Color(0xFFE0F0FF),
      ),
      PalaceInfo(
        name: 'Cung Phúc Đức',
        description: 'Vô chính diệu',
        imagePath: 'assets/images/lasotuvi/cungphucduc.png',
        backgroundColor: const Color(0xFFE0FFE0),
      ),
      PalaceInfo(
        name: 'Cung Tài Bạch',
        description: 'Thiên Cơ, Cự Môn',
        imagePath: 'assets/images/lasotuvi/cungtaibach.png',
        backgroundColor: const Color(0xFFFFF0E0),
      ),
      PalaceInfo(
        name: 'Cung Quan Lộc',
        description: 'Thiên Cơ, Cự Môn',
        imagePath: 'assets/images/lasotuvi/cungquanloc.png',
        backgroundColor: const Color(0xFFE0F0E0),
      ),
      PalaceInfo(
        name: 'Cung Tật Ách',
        description: 'Thiên Cơ, Cự Môn',
        imagePath: 'assets/images/lasotuvi/cungtatach.png',
        backgroundColor: const Color(0xFFF0E0FF),
      ),
    ];
  }

  List<PalaceInfo> _getOuterPalaces() {
    return [
      PalaceInfo(
        name: 'Cung Phu Thê',
        description: 'Thiên Lương',
        imagePath: 'assets/images/lasotuvi/cungphuthe.png',
        backgroundColor: const Color(0xFFFFE0F0),
      ),
      PalaceInfo(
        name: 'Cung Phụ Mẫu',
        description: 'Thiên Cơ, Cự Môn',
        imagePath: 'assets/images/lasotuvi/cungphumau.png',
        backgroundColor: const Color(0xFFE0FFE0),
      ),
      PalaceInfo(
        name: 'Cung Tử Tức',
        description: 'Vô chính diệu',
        imagePath: 'assets/images/lasotuvi/cungtutuc.png',
        backgroundColor: const Color(0xFFE0F0FF),
      ),
      PalaceInfo(
        name: 'Cung Điền Trạch',
        description: 'Thiên Cơ, Cự Môn',
        imagePath: 'assets/images/lasotuvi/cungdientrach.png',
        backgroundColor: const Color(0xFFFFF0E0),
      ),
      PalaceInfo(
        name: 'Cung Nô Bộc',
        description: 'Thiên Cơ, Cự Môn',
        imagePath: 'assets/images/lasotuvi/cungnoboc.png',
        backgroundColor: const Color(0xFFE0F0E0),
      ),
      PalaceInfo(
        name: 'Cung Thiên Di',
        description: 'Thiên Cơ, Cự Môn',
        imagePath: 'assets/images/lasotuvi/cungthiendi.png',
        backgroundColor: const Color(0xFFF0E0FF),
      ),
    ];
  }
}

class PalaceInfo {
  final String name;
  final String description;
  final String imagePath;
  final Color backgroundColor;

  PalaceInfo({
    required this.name,
    required this.description,
    required this.imagePath,
    required this.backgroundColor,
  });
}
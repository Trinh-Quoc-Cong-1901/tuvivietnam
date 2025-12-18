import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../controllers/horoscope_palace_detail_controller.dart';

class PalaceCard extends StatelessWidget {
  final HoroscopePalaceDetailController controller;

  const PalaceCard({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFFFFFFFF),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: const Color(0xFFFFFFFF),
          width: 2.5,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF000000).withValues(alpha: 0.1),
            offset: const Offset(2, 3),
            blurRadius: 4,
            spreadRadius: 0,
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(12.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Top row: palace position, function with body palace indicator, and number
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Left: Palace position
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      controller.getPalacePosition(),
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFFBA2F2F),
                        fontFamily: 'SVN-Gilroy',
                      ),
                    ),
                  ),
                ),

                // Center: Palace function with body palace indicator
                Expanded(
                  flex: 2,
                  child: Center(
                    child: _buildPalaceFunctionWithBodyIndicator(),
                  ),
                ),

                // Right: Number
                Expanded(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      controller.getPalaceNumber(),
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF2E2E2E),
                        fontFamily: 'SVN-Gilroy',
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 3.h),

            // Main star with brightness - with proper constraints
            SizedBox(
              width: double.infinity,
              child: Center(child: _buildMainStarDisplay()),
            ),
            SizedBox(height: 18.h),

            // Stars columns with increased height
            SizedBox(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(width: 10.w),

                  // Left column
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: _buildStarColumn(controller.getLeftStars()),
                      ),
                    ),
                  ),

                  SizedBox(width: 60.w),

                  // Right column
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: _buildStarColumn(controller.getRightStars()),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 12.h),

            // Bottom row: additional palace info
            Row(
              children: [
                // Left: Earthly branch
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      controller.getEarthlyBranch(),
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF2E2E2E),
                        fontFamily: 'SVN-Gilroy',
                      ),
                    ),
                  ),
                ),

                // Center: Additional info like "Quan Đối"
                Expanded(
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        controller.getAdditionalInfo(),
                        style: TextStyle(
                          fontSize: 20.sp,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF2E2E2E),
                          fontFamily: 'SVN-Gilroy',
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ),

                // Right: Month number with "th." prefix
                Expanded(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      controller.getMonthNumber(),
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF2E2E2E),
                        fontFamily: 'SVN-Gilroy',
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Build palace function with body palace indicator
  Widget _buildPalaceFunctionWithBodyIndicator() {
    final isBodyPalace = controller.isBodyPalace();

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          controller.getPalaceFunction(),
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF212121),
            fontFamily: 'SVN-Gilroy',
          ),
        ),
        if (isBodyPalace) ...[
          SizedBox(width: 4.w),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.h),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF0F0),
              border: Border.all(color: const Color(0xFFE53935), width: 1),
              borderRadius: BorderRadius.circular(4.r),
            ),
            child: Text(
              'Thân',
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
                color: const Color(0xFFE53935),
                fontFamily: 'SVN-Gilroy',
              ),
            ),
          ),
        ],
      ],
    );
  }

  /// Build main star display with proper color based on hanh
  Widget _buildMainStarDisplay() {
    final mainStarText = controller.getMainStarDisplay();
    if (mainStarText.isEmpty) {
      return const SizedBox.shrink();
    }

    // Get main star data for color mapping
    final mainStarData = controller.getMainStarData();
    final starColor = mainStarData != null
        ? _getStarColor(mainStarData)
        : const Color(0xFF2E2E2E);

    return Text(
      mainStarText,
      style: TextStyle(
        fontSize: 22.sp,
        fontWeight: FontWeight.w700,
        color: starColor,
        fontFamily: 'SVN-Gilroy',
      ),
      textAlign: TextAlign.center,
    );
  }

  /// Build star column with proper colors based on hanh (Wu Xing elements)
  List<Widget> _buildStarColumn(List<Map<String, dynamic>> stars) {
    return stars.map((star) {
      final starName = star['name']?.toString() ?? '';
      if (starName.isEmpty) return const SizedBox.shrink();

      // Use Wu Xing color mapping like in lich-am app
      final starColor = _getStarColor(star);

      return Padding(
        padding: EdgeInsets.only(bottom: 4.h),
        child: Text(
          starName,
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
            color: starColor,
            fontFamily: 'SVN-Gilroy',
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      );
    }).toList();
  }

  /// Star color mapping based on hanh (Wu Xing elements) - same as lich-am app
  Color _getStarColor(Map<String, dynamic> star) {
    final hanh = star['hanh']?.toString().toLowerCase() ?? '';

    // First priority: Check for hanh (Wu Xing elements) colors
    if (hanh.isNotEmpty) {
      switch (hanh) {
        case 'thuỷ':
        case 'thủy':
        case 'thuy':
          return const Color(0xFF328EAF); // THUY - Blue
        case 'mộc':
        case 'moc':
          return const Color(0xFF3E8C22); // MOC - Green
        case 'hỏa':
        case 'hoả':
        case 'hoa':
          return const Color(0xFFDD3A3A); // HOA - Red
        case 'thổ':
        case 'tho':
          return const Color(0xFFDB8A42); // THO - Orange
        case 'kim':
          return const Color(0xFF9C9C9C); // KIM - Gray
      }
    }

    return const Color.fromARGB(255, 0, 0, 0); // Default black when no hanh color defined
  }
}
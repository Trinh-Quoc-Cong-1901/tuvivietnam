import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../core/models/horoscope_api_models.dart';
import '../controllers/horoscope_interpretation_controller.dart';
import 'zoomable_horoscope_dialog.dart';

/// Widget for horoscope chart icon in AppBar
class HoroscopeChartIcon extends StatelessWidget {
  const HoroscopeChartIcon({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(right: 14.w),
      child: GestureDetector(
        onTap: () => _showHoroscopeChart(context),
        child: Image.asset(
          'assets/icons/laso.png',
          width: 38.w,
        ),
      ),
    );
  }

  /// Show horoscope chart using cached image system (similar to lich-am)
  void _showHoroscopeChart(BuildContext context) {
    try {
      final controller = Get.find<HoroscopeInterpretationController>();

      // Get data from controller
      final name = controller.name.value;
      final gender = controller.gender.value;
      final birthDateString = controller.birthDate.value;
      final birthHour = controller.birthHour.value;
      final horoscopeData = controller.horoscopeData.value;
      final imageUrl = controller.imageUrl.value;
      final localImagePath = controller.localImagePath.value;

      // Check if we have image data
      if (imageUrl.isEmpty && localImagePath.isEmpty) {
        Get.snackbar(
          'Thông báo',
          'Không có ảnh lá số để hiển thị.',
          backgroundColor: Colors.orange,
          colorText: Colors.white,
          snackPosition: SnackPosition.TOP,
        );
        return;
      }

      // Convert string birthDate to DateTime
      DateTime? birthDate;
      if (birthDateString.isNotEmpty) {
        try {
          final parts = birthDateString.split('/');
          if (parts.length == 3) {
            birthDate = DateTime(
              int.parse(parts[2]), // year
              int.parse(parts[1]), // month
              int.parse(parts[0]), // day
            );
          }
        } catch (e) {
          debugPrint('Error parsing birth date: $e');
        }
      }

      // Create horoscope item for cached image system
      final horoscopeItem = HoroscopeItem(
        hoTen: name,
        gioiTinh: gender,
        ngaySinh: birthDate ?? DateTime.now(),
        gioSinh: birthHour,
        namXem: int.tryParse(controller.viewYear.value) ?? DateTime.now().year,
        data: horoscopeData,
        createdAt: DateTime.now().toIso8601String(),
        localImagePath: localImagePath.isEmpty ? null : localImagePath,
        cachedImageUrl: imageUrl.isEmpty ? null : imageUrl,
      );

      // Show zoomable dialog with image data from controller
      ZoomableHoroscopeDialog.show(
        context,
        horoscopeItem: horoscopeItem,
        localImagePath: localImagePath.isEmpty ? null : localImagePath,
        cachedImageUrl: imageUrl.isEmpty ? null : imageUrl,
      );
    } catch (e) {
      debugPrint('❌ Error showing horoscope chart: $e');

      Get.snackbar(
        'Thông báo',
        'Không thể hiển thị lá số. Vui lòng thử lại.',
        backgroundColor: Colors.orange,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
    }
  }
}
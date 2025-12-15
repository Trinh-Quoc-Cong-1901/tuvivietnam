import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';

enum CoupleGender { male, female }

class CouplePerson {
  final String name;
  final String destiny;
  final String cungThan;
  final String birthDate;
  final String calendarType;
  final String timeRange;
  final CoupleGender gender;

  const CouplePerson({
    required this.name,
    required this.destiny,
    required this.cungThan,
    required this.birthDate,
    required this.calendarType,
    required this.timeRange,
    required this.gender,
  });
}

class CompatibilityCoupleController extends GetxController {
  final Rx<CouplePerson> personOne = const CouplePerson(
    name: 'Nguyễn Thùy Trang',
    destiny: 'Thiên Lương',
    cungThan: 'Mệnh',
    birthDate: '03/06/2002',
    calendarType: 'DL',
    timeRange: 'Tý (23h-1h)',
    gender: CoupleGender.female,
  ).obs;

  final Rx<CouplePerson> personTwo = const CouplePerson(
    name: 'Lê Anh Tuấn',
    destiny: 'Thiên Cơ',
    cungThan: 'Thiên Di',
    birthDate: '07/09/2000',
    calendarType: 'DL',
    timeRange: 'Mão (7h-9h)',
    gender: CoupleGender.male,
  ).obs;

  Color getGenderColor(CoupleGender gender) {
    return gender == CoupleGender.female
        ? AppColors.textFemale
        : AppColors.textMale;
  }

  Color getBackgroundColor(CoupleGender gender) {
    return gender == CoupleGender.female
        ? AppColors.backgroundPink
        : AppColors.backgroundGreen;
  }

  Color getBorderColor(CoupleGender gender) {
    return gender == CoupleGender.female
        ? AppColors.borderFemale
        : AppColors.borderMale;
  }

  String getGenderLabel(CoupleGender gender) {
    return gender == CoupleGender.female ? 'Nữ' : 'Nam';
  }

  void navigateToAddProfile() {
    Get.snackbar(
      'Thông báo',
      'Chuyển sang màn hình thêm/chỉnh sửa lá số.',
      snackPosition: SnackPosition.BOTTOM,
    );
  }
}

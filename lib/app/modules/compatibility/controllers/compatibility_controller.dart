import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Giới tính
enum CompatibilityGender { male, female }

/// Model 1 người
class CompatibilityPerson {
  final String name;
  final String destiny; // Cung mệnh
  final String birthDate;
  final String calendarType; // DL hoặc AL
  final String timeRange;
  final CompatibilityGender gender;

  const CompatibilityPerson({
    required this.name,
    required this.destiny,
    required this.birthDate,
    required this.calendarType,
    required this.timeRange,
    required this.gender,
  });
}

/// Model kết quả tương hợp
class CompatibilityResult {
  final CompatibilityPerson firstPerson;
  final CompatibilityPerson secondPerson;
  final int score; // Điểm hợp
  final String conclusion; // Kết luận
  final String description; // Diễn giải

  const CompatibilityResult({
    required this.firstPerson,
    required this.secondPerson,
    required this.score,
    required this.conclusion,
    required this.description,
  });
}

class CompatibilityController extends GetxController {
  /// Người thứ nhất
  final Rx<CompatibilityPerson> personOne = const CompatibilityPerson(
    name: 'Nguyễn Thùy Trang',
    destiny: 'Thiên Lương',
    birthDate: '03/06/2002',
    calendarType: 'DL',
    timeRange: 'Tý (23h - 1h)',
    gender: CompatibilityGender.female,
  ).obs;

  /// Người thứ hai
  final Rx<CompatibilityPerson> personTwo = const CompatibilityPerson(
    name: 'Trần Minh Quân',
    destiny: 'Thái Dương',
    birthDate: '15/08/2000',
    calendarType: 'DL',
    timeRange: 'Dậu (17h - 19h)',
    gender: CompatibilityGender.male,
  ).obs;

  /// Kết quả hợp tuổi
  final Rx<CompatibilityResult> result = const CompatibilityResult(
    firstPerson: CompatibilityPerson(
      name: 'Nguyễn Thùy Trang',
      destiny: 'Thiên Lương',
      birthDate: '03/06/2002',
      calendarType: 'DL',
      timeRange: 'Tý (23h - 1h)',
      gender: CompatibilityGender.female,
    ),
    secondPerson: CompatibilityPerson(
      name: 'Trần Minh Quân',
      destiny: 'Thái Dương',
      birthDate: '15/08/2000',
      calendarType: 'DL',
      timeRange: 'Dậu (17h - 19h)',
      gender: CompatibilityGender.male,
    ),
    score: 85,
    conclusion: 'Rất hợp',
    description:
        'Hai bạn có cung mệnh tương sinh, dễ hòa hợp trong tình cảm và công việc. '
        'Nếu biết tôn trọng và chia sẻ, mối quan hệ sẽ rất bền vững.',
  ).obs;

  /// Màu theo giới tính
  Color genderColor(CompatibilityGender gender) {
    return gender == CompatibilityGender.female
        ? const Color(0xFFBD16A7) // Hồng tím
        : const Color(0xFF067647); // Xanh lá
  }

  /// Nhãn giới tính
  String genderLabel(CompatibilityGender gender) {
    return gender == CompatibilityGender.female ? 'Nữ' : 'Nam';
  }

  /// Giả lập refresh
  Future<void> refreshData() async {
    await Future.delayed(const Duration(milliseconds: 600));
  }
}

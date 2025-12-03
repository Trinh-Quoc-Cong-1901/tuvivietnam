import 'package:flutter/material.dart';
import 'package:get/get.dart';

enum HoroscopeGender { male, female }

class HoroscopeSheet {
  final String id;
  final String title;
  final String name;
  final String destiny; // Cung mệnh
  final String body; // Cung thân
  final String birthDate;
  final String calendarType; // DL or AL
  final String timeRange;
  final HoroscopeGender gender;

  const HoroscopeSheet({
    required this.id,
    required this.title,
    required this.name,
    required this.destiny,
    required this.body,
    required this.birthDate,
    required this.calendarType,
    required this.timeRange,
    required this.gender,
  });
}

class HoroscopeController extends GetxController {
  final RxString userName = 'Thùy Trang'.obs;
  final Rx<HoroscopeSheet> activeSheet = const HoroscopeSheet(
    id: 'main',
    title: 'Lá số 1',
    name: 'Nguyễn Thùy Trang',
    destiny: 'Thiên Lương',
    body: 'Mệnh',
    birthDate: '03/06/2002',
    calendarType: 'DL',
    timeRange: 'Tý (23h - 1h)',
    gender: HoroscopeGender.female,
  ).obs;

  final RxList<HoroscopeSheet> savedSheets = <HoroscopeSheet>[
    const HoroscopeSheet(
      id: 'sheet-2',
      title: 'Lá số 2',
      name: 'Nguyễn Thùy Trang',
      destiny: 'Thiên Lương',
      body: 'Mệnh',
      birthDate: '03/06/2002',
      calendarType: 'DL',
      timeRange: 'Tý (23h - 1h)',
      gender: HoroscopeGender.female,
    ),
    const HoroscopeSheet(
      id: 'sheet-3',
      title: 'Lá số 3',
      name: 'Nguyễn Thùy Trang',
      destiny: 'Thiên Lương',
      body: 'Mệnh',
      birthDate: '03/06/2002',
      calendarType: 'AL',
      timeRange: 'Tý (23h - 1h)',
      gender: HoroscopeGender.male,
    ),
  ].obs;

  Color genderColor(HoroscopeGender gender) {
    return gender == HoroscopeGender.female
        ? const Color(0xFFBD16A7) // magenta
        : const Color(0xFF067647); // green
  }

  String genderLabel(HoroscopeGender gender) {
    return gender == HoroscopeGender.female ? 'Nữ' : 'Nam';
  }

  Future<void> refreshData() async {
    await Future.delayed(const Duration(milliseconds: 600));
  }
}

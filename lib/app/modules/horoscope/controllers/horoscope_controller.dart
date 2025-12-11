import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/services/horoscope_storage_service.dart';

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

  /// Convert from SavedHoroscopeItem
  factory HoroscopeSheet.fromSavedItem(SavedHoroscopeItem item) {
    return HoroscopeSheet(
      id: item.id,
      title: item.title,
      name: item.name,
      destiny: item.cungMenh ?? 'Chưa xác định',
      body: item.cungThan ?? 'Chưa xác định',
      birthDate: '${item.birthDate.day.toString().padLeft(2, '0')}/${item.birthDate.month.toString().padLeft(2, '0')}/${item.birthDate.year}',
      calendarType: item.isLunar ? 'AL' : 'DL',
      timeRange: item.birthHour,
      gender: item.gender == 'Nữ' ? HoroscopeGender.female : HoroscopeGender.male,
    );
  }
}

class HoroscopeController extends GetxController {
  final HoroscopeStorageService _storageService = HoroscopeStorageService.instance;

  final RxString userName = 'User'.obs; // Will be updated from first horoscope
  final Rxn<HoroscopeSheet> activeSheet = Rxn<HoroscopeSheet>();
  final RxList<HoroscopeSheet> savedSheets = <HoroscopeSheet>[].obs;
  final RxBool isLoading = false.obs;

  Color genderColor(HoroscopeGender gender) {
    return gender == HoroscopeGender.female
        ? const Color(0xFFBD16A7) // magenta
        : const Color(0xFF067647); // green
  }

  String genderLabel(HoroscopeGender gender) {
    return gender == HoroscopeGender.female ? 'Nữ' : 'Nam';
  }

  @override
  void onInit() {
    super.onInit();
    loadHoroscopeData();
  }

  /// Load horoscope data from storage
  Future<void> loadHoroscopeData() async {
    try {
      isLoading.value = true;

      final savedItems = await _storageService.loadHoroscopeList();

      // Convert SavedHoroscopeItem to HoroscopeSheet
      final sheets = savedItems.map((item) => HoroscopeSheet.fromSavedItem(item)).toList();

      savedSheets.value = sheets;

      // Set active sheet to the first one if available
      if (sheets.isNotEmpty) {
        activeSheet.value = sheets.first;
        userName.value = sheets.first.name.split(' ').last; // Use last name as display name
      } else {
        activeSheet.value = null;
        userName.value = 'User';
      }

      print('📊 Loaded ${sheets.length} horoscopes');
    } catch (e) {
      print('❌ Error loading horoscope data: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// Refresh data from storage
  Future<void> refreshData() async {
    await loadHoroscopeData();
  }

  /// Check if user has any saved horoscopes
  bool get hasHoroscopes => savedSheets.isNotEmpty;

  /// Navigate to create horoscope if no horoscopes exist
  void checkAndNavigateToCreate() {
    if (!hasHoroscopes) {
      Get.toNamed('/horoscope-create');
    }
  }
}

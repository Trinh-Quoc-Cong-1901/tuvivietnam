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

      // Sort by createdAt ascending (oldest first)
      savedItems.sort((a, b) => a.createdAt.compareTo(b.createdAt));

      // Convert SavedHoroscopeItem to HoroscopeSheet
      final allSheets = savedItems.map((item) => HoroscopeSheet.fromSavedItem(item)).toList();

      if (allSheets.isNotEmpty) {
        // First horoscope (oldest) becomes the active sheet and stays fixed
        activeSheet.value = allSheets.first;
        userName.value = allSheets.first.name.split(' ').last;

        // Remaining horoscopes (from 2nd onwards) go to saved sheets list
        savedSheets.value = allSheets.length > 1 ? allSheets.skip(1).toList() : [];

        print('📊 Loaded ${allSheets.length} horoscopes - Active: ${activeSheet.value?.name}, List: ${savedSheets.length}');
      } else {
        activeSheet.value = null;
        userName.value = 'User';
        savedSheets.value = [];
        print('📊 No horoscopes found');
      }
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

  /// Set active horoscope by name (used when returning from interpretation screen)
  void setActiveHoroscopeByName(String name) {
    try {
      // Create combined list to search in all horoscopes
      final allSheets = <HoroscopeSheet>[];
      if (activeSheet.value != null) allSheets.add(activeSheet.value!);
      allSheets.addAll(savedSheets);

      final targetSheet = allSheets.firstWhere(
        (sheet) => sheet.name == name,
      );

      // Temporarily set as active sheet (will reset on next refresh)
      activeSheet.value = targetSheet;
      userName.value = targetSheet.name.split(' ').last;
      print('✅ Temporarily set active horoscope to: ${targetSheet.name}');
    } catch (e) {
      print('⚠️ Could not find horoscope with name: $name, keeping current active sheet');
    }
  }

  /// Set active horoscope by horoscope data
  Future<void> setActiveHoroscopeByData(Map<String, dynamic> horoscopeData) async {
    try {
      final targetName = horoscopeData['name'] as String?;
      if (targetName != null && targetName.isNotEmpty) {
        // First refresh data to ensure we have latest
        await refreshData();
        // Then set active horoscope
        setActiveHoroscopeByName(targetName);
      }
    } catch (e) {
      print('⚠️ Could not set active horoscope by data: $e');
    }
  }

  /// Check if user has any saved horoscopes
  bool get hasHoroscopes => activeSheet.value != null || savedSheets.isNotEmpty;

  /// Navigate to create horoscope if no horoscopes exist
  void checkAndNavigateToCreate() {
    if (!hasHoroscopes) {
      Get.toNamed('/horoscope-create');
    }
  }
}

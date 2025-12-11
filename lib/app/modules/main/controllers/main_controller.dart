import 'package:get/get.dart';
import '../../../core/services/horoscope_storage_service.dart';
import 'dart:async';

class MainController extends GetxController {
  var tabIndex = 0.obs; // Default to Luận giải (index 0)

  // Flag to prevent infinite redirect loops
  bool _hasCheckedHoroscope = false;

  @override
  void onInit() {
    super.onInit();
    print('🚀 MainController onInit() called - tabIndex initialized to ${tabIndex.value}');

    // Check horoscope data after a short delay to ensure UI is ready
    Timer(const Duration(milliseconds: 300), () {
      _checkHoroscopeDataAndNavigate();
    });
  }

  /// Check if user has horoscope data, navigate to create if not
  Future<void> _checkHoroscopeDataAndNavigate() async {
    // Prevent multiple checks during the same session
    if (_hasCheckedHoroscope) {
      print('⚠️ Horoscope check already performed this session, skipping...');
      return;
    }

    try {
      print('🔍 Checking horoscope data...');

      final storageService = HoroscopeStorageService.instance;
      final horoscopeList = await storageService.loadHoroscopeList();

      print('📊 Found ${horoscopeList.length} horoscope(s) in storage');

      _hasCheckedHoroscope = true; // Mark as checked

      if (horoscopeList.isEmpty) {
        print('🚀 No horoscope found, navigating to create screen...');

        // Navigate to horoscope create screen
        Get.toNamed('/horoscope-create');
      } else {
        print('✅ Horoscope data exists, staying in main screen');
      }
    } catch (e) {
      print('❌ Error checking horoscope data: $e');
      _hasCheckedHoroscope = true; // Mark as checked even on error
      // Don't navigate if there's an error, stay in main screen
    }
  }

  /// Force refresh horoscope check (call when new horoscope is created)
  void refreshHoroscopeCheck() {
    print('🔄 Resetting horoscope check flag...');
    _hasCheckedHoroscope = false;
  }

  void changeTabIndex(int index) {
    print('📱 Changing tab index from ${tabIndex.value} to $index');
    tabIndex.value = index;
  }
}
import 'dart:async';
import 'package:get/get.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/services/horoscope_storage_service.dart';

class SplashController extends GetxController {

  @override
  void onInit() {
    super.onInit();
    print('🚀 SplashController onInit() called');
    print('📱 SplashController initialized successfully');

    // Add some delay to ensure all services are ready
    Timer(const Duration(milliseconds: 100), () {
      print('🔄 Starting navigation process...');
      _navigateToMainScreen();
    });
  }


  void _navigateToMainScreen() {
    print('⏰ Setting up navigation timer (2 seconds)');
    Timer(const Duration(seconds: 2), () {
      print('🚪 Timer completed, checking user state...');
      try {
        print('🔍 Checking StorageService state...');

        // Test if StorageService is working
        try {
          print('📊 Testing StorageService access...');
          bool testAccess = StorageService.isFirstTime;
          print('✅ StorageService accessible, first test value: $testAccess');
        } catch (storageError) {
          print('❌ StorageService error: $storageError');
          print('🚨 Force navigating to onboarding due to storage issue');
          Get.offNamed('/onboarding');
          return;
        }

        // Debug: Print full storage state
        print('📋 Getting full storage state...');
        StorageService.debugPrintState();

        _navigateBasedOnUserState();
      } catch (e, stackTrace) {
        print('❌ Critical navigation error: $e');
        print('📜 Stack trace: $stackTrace');
        print('🚨 Emergency fallback to main screen');

        try {
          Get.offNamed('/main');
          print('✅ Emergency navigation successful');
        } catch (fallbackError) {
          print('💥 Even fallback failed: $fallbackError');
          print('🆘 This should never happen!');
        }
      }
    });
  }

  /// Enhanced navigation logic that considers horoscope data for returning users
  Future<void> _navigateBasedOnUserState() async {
    try {
      // Debug: Check current storage state
      bool isFirstTime = StorageService.isFirstTime;
      bool onboardingCompleted = StorageService.isOnboardingCompleted;
      bool isLoggedIn = StorageService.isLoggedIn;

      print('🔍 CURRENT STATE:');
      print('  ├── isFirstTime: $isFirstTime');
      print('  ├── onboardingCompleted: $onboardingCompleted');
      print('  └── isLoggedIn: $isLoggedIn');

      // If first time or onboarding not completed -> go to onboarding
      if (isFirstTime || !onboardingCompleted) {
        print('👋 First time user, navigating to onboarding...');
        Get.offNamed('/onboarding');
        return;
      }

      // If onboarding completed but not logged in -> go to login
      if (!isLoggedIn) {
        print('🔐 User needs to login, navigating to login...');
        Get.offNamed('/login');
        return;
      }

      // If logged in -> check horoscope data for returning users
      print('🔍 Logged in user detected, checking horoscope data...');

      final horoscopeService = HoroscopeStorageService.instance;
      final horoscopeList = await horoscopeService.loadHoroscopeList();

      print('📊 Found ${horoscopeList.length} horoscope(s) in storage');

      if (horoscopeList.isEmpty) {
        print('📝 No horoscope data found, navigating to horoscope create...');
        Get.offNamed('/horoscope-create');
      } else {
        print('🏠 Horoscope data exists, navigating to main screen...');
        Get.offNamed('/main');
      }

      print('✅ Navigation command executed successfully');
    } catch (e) {
      print('❌ Error in navigation logic: $e');
      print('🔄 Falling back to basic StorageService navigation...');

      // Fallback to basic navigation
      String nextRoute = StorageService.getNextRoute();
      Get.offNamed(nextRoute.isEmpty ? '/main' : nextRoute);
    }
  }
}
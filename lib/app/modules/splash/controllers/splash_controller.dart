import 'dart:async';
import 'package:get/get.dart';
import '../../../core/services/storage_service.dart';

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

        // Debug: Check current storage state
        bool isFirstTime = StorageService.isFirstTime;
        bool onboardingCompleted = StorageService.isOnboardingCompleted;
        bool isLoggedIn = StorageService.isLoggedIn;

        print('🔍 CURRENT STATE:');
        print('  ├── isFirstTime: $isFirstTime');
        print('  ├── onboardingCompleted: $onboardingCompleted');
        print('  └── isLoggedIn: $isLoggedIn');

        // Get next route based on user state
        String nextRoute = StorageService.getNextRoute();
        print('📍 Next route determined: $nextRoute');

        // Validate route
        if (nextRoute.isEmpty) {
          print('⚠️ Empty route detected, defaulting to /main');
          nextRoute = '/main';
        }

        print('🚀 Preparing to navigate to: $nextRoute');

        // Navigate based on the determined route
        switch (nextRoute) {
          case '/onboarding':
            print('👋 First time user, navigating to onboarding...');
            Get.offNamed('/onboarding');
            break;
          case '/login':
            print('🔐 User needs to login, navigating to login...');
            Get.offNamed('/login');
            break;
          case '/main':
            print('🏠 Logged in user, navigating to main screen...');
            Get.offNamed('/main');
            break;
          default:
            print('❓ Unknown route: $nextRoute, falling back to main...');
            Get.offNamed('/main');
            break;
        }
        print('✅ Navigation command executed successfully');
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
}
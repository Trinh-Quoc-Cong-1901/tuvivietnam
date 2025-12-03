import 'dart:async';
import 'package:get/get.dart';
import '../../../core/services/storage_service.dart';

class SplashController extends GetxController {

  @override
  void onInit() {
    super.onInit();
    print('🚀 SplashController onInit() called');
    print('📱 SplashController initialized successfully');
    _navigateToMainScreen();
  }


  void _navigateToMainScreen() {
    print('⏰ Setting up navigation timer (2 seconds)');
    Timer(const Duration(seconds: 2), () {
      print('🚪 Timer completed, checking user state...');
      try {
        // Debug: Print full storage state
        StorageService.debugPrintState();

        // Debug: Check current storage state
        bool isFirstTime = StorageService.isFirstTime;
        bool onboardingCompleted = StorageService.isOnboardingCompleted;
        bool isLoggedIn = StorageService.isLoggedIn;

        print('🔍 DEBUG - isFirstTime: $isFirstTime');
        print('🔍 DEBUG - onboardingCompleted: $onboardingCompleted');
        print('🔍 DEBUG - isLoggedIn: $isLoggedIn');

        // Get next route based on user state
        String nextRoute = StorageService.getNextRoute();
        print('📍 Next route determined: $nextRoute');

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
            print('❓ Unknown route, falling back to onboarding...');
            Get.offNamed('/onboarding');
            break;
        }
        print('✅ Navigation successful');
      } catch (e) {
        print('❌ Navigation failed: $e');
        // Fallback to utilities in case of error
        Get.offNamed('/utilities');
      }
    });
  }
}
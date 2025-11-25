import 'dart:async';
import 'package:get/get.dart';

import '../../../routes/app_pages.dart';

class SplashController extends GetxController {
  // Observable for progress
  final RxDouble progress = 0.0.obs;

  // Timer for progress animation
  Timer? _progressTimer;

  @override
  void onInit() {
    super.onInit();
    print('🚀 SplashController onInit() called');
    _startProgressAnimation();
    _navigateToMainScreen();
  }

  @override
  void onClose() {
    _progressTimer?.cancel();
    super.onClose();
  }

  void _startProgressAnimation() {
    print('🔥 Starting progress animation');
    _progressTimer = Timer.periodic(const Duration(milliseconds: 50), (timer) {
      if (progress.value >= 1.0) {
        print('✅ Progress animation completed');
        timer.cancel();
      } else {
        progress.value += 0.025;
        print('📊 Progress: ${(progress.value * 100).toInt()}%');
      }
    });
  }

  void _navigateToMainScreen() {
    print('⏰ Setting up navigation timer (2 seconds)');
    Timer(const Duration(seconds: 2), () {
      print('🚪 Timer completed, navigating to onboarding...');
      try {
        Get.offNamed(Routes.ONBOARDING);
        print('✅ Navigation to ${Routes.ONBOARDING} successful');
      } catch (e) {
        print('❌ Navigation failed: $e');
      }
    });
  }
}
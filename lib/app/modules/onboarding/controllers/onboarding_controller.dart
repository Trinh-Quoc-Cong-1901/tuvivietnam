import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/services/storage_service.dart';

class OnboardingController extends GetxController {
  final PageController pageController = PageController();
  final RxInt currentIndex = 0.obs;

  @override
  void onInit() {
    super.onInit();
  }

  // Onboarding data
  final List<OnboardingData> pages = [
    OnboardingData(
      imageAsset: 'assets/images/onboarding1.png',
      title: 'Khám Phá Bản Thân, Giải Mã Vận Mệnh',
      description:
          'Tử vi chuyên sâu giúp bạn hiểu rõ tiềm năng, đưa ra quyết định sáng suốt.',
    ),
    OnboardingData(
      imageAsset: 'assets/images/onboarding2.png',
      title: 'Lá Số Tử Vi Của Riêng Bạn',
      description:
          'Luận giải lá số chi tiết từ Ngày Sinh, Giờ Sinh và Nơi Sinh.',
    ),
    OnboardingData(
      imageAsset: 'assets/images/onboarding3.png',
      title: 'Dự Đoán Tương Lai, Chủ Động Cuộc Sống',
      description:
          'Nhận lời khuyên về sự nghiệp, tình yêu và sức khỏe, giúp nắm bắt cơ hội và tránh xa rủi ro.',
    ),
  ];

  bool get isLastPage => currentIndex.value == pages.length - 1;

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }

  void onPageChanged(int index) {
    currentIndex.value = index;
  }

  void navigateToMainScreen() async {
    // Mark onboarding as completed and app as opened
    await StorageService.markOnboardingCompleted();
    await StorageService.markAppOpened();

    // Use StorageService logic to determine next route
    String nextRoute = StorageService.getNextRoute();
    print('🎯 Onboarding completed, navigating to: $nextRoute');

    // Navigate based on user state (should be /login since user hasn't logged in yet)
    Get.offAllNamed(nextRoute);
  }

  void onNextPressed() {
    if (currentIndex.value < pages.length - 1) {
      pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      navigateToMainScreen();
    }
  }
}

class OnboardingData {
  final String imageAsset;
  final String title;
  final String description;

  OnboardingData({
    required this.imageAsset,
    required this.title,
    required this.description,
  });
}
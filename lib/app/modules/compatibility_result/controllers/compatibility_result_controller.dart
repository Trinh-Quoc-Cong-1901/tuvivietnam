import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/services/compatibility_couple_storage_service.dart';
import '../../../core/services/compatibility_partner_storage_service.dart';

class CompatibilityResultController extends GetxController {
  RxInt selectedTab = 0.obs;
  final scrollController = ScrollController();
  final RxBool showScrollToTop = false.obs;

  // Couple data
  final Rx<SavedCoupleData?> coupleData = Rx<SavedCoupleData?>(null);
  final CompatibilityCoupleStorageService _coupleStorageService =
      CompatibilityCoupleStorageService.instance;

  // Partner data
  final Rx<SavedPartnerData?> partnerData = Rx<SavedPartnerData?>(null);
  final CompatibilityPartnerStorageService _partnerStorageService =
      CompatibilityPartnerStorageService.instance;

  // Type of compatibility: couple or partner
  final RxString compatibilityType = 'couple'.obs;

  // Computed getters for horoscope images
  String? get person1ImageUrl {
    if (compatibilityType.value == 'couple') {
      return coupleData.value?.personOne.imageUrl;
    } else {
      return partnerData.value?.personOne.imageUrl;
    }
  }

  String? get person2ImageUrl {
    if (compatibilityType.value == 'couple') {
      return coupleData.value?.personTwo.imageUrl;
    } else {
      return partnerData.value?.personTwo.imageUrl;
    }
  }

  // Current tab image based on selected tab
  String? get currentTabImageUrl {
    switch (selectedTab.value) {
      case 0: // "Lá số của tôi"
        return person1ImageUrl;
      case 1: // "Lá số đối phương"
        return person2ImageUrl;
      default:
        return person1ImageUrl ?? person2ImageUrl;
    }
  }

  void _onScroll() {
    showScrollToTop.value = scrollController.offset > 200;
  }

  void changeTab(int index) {
    selectedTab.value = index;
  }

  void overviewCompatibility() {
    Get.toNamed('/compatibility-overview');
  }

  /// Smart back navigation - phân biệt 2 trường hợp bằng cách khác
  void smartBackNavigation() {
    final targetRoute = compatibilityType.value == 'couple'
        ? '/compatibility-couple'
        : '/compatibility-partner';

    // Kiểm tra có thể pop 2 lần không (tức là có đủ 2 route trước đó)
    if (Navigator.of(Get.context!).canPop()) {
      Get.back(); // result → create

      if (Navigator.of(Get.context!).canPop()) {
        Get.back(); // create → previous

        // Kiểm tra xem route hiện tại có phải target route không
        if (Get.currentRoute == targetRoute) {
          // TRƯỜNG HỢP 2: Đã back về target route thành công
          return;
        } else {
          // TRƯỜNG HỢP 1: Back về compatibility, cần navigate đến target route
          Get.toNamed(targetRoute);
        }
      } else {
        // Chỉ có 1 route, dùng offAllNamed
        Get.offAllNamed(targetRoute);
      }
    } else {
      // Không thể pop, dùng offAllNamed
      Get.offAllNamed(targetRoute);
    }
  }


  void scrollToTop() {
    scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeInOut,
    );
  }

  /// Load compatibility data from storage based on type
  Future<void> loadCompatibilityData() async {
    try {
      if (compatibilityType.value == 'couple') {
        final data = await _coupleStorageService.loadCoupleData();
        coupleData.value = data;
        print('📊 Loaded couple data: ${data?.personOne.name} + ${data?.personTwo.name}');
      } else {
        final data = await _partnerStorageService.loadPartnerData();
        partnerData.value = data;
        print('📊 Loaded partner data: ${data?.personOne.name} + ${data?.personTwo.name}');
      }
      print('🖼️ Person 1 image: ${person1ImageUrl}');
      print('🖼️ Person 2 image: ${person2ImageUrl}');
    } catch (e) {
      print('❌ Error loading compatibility data: $e');
    }
  }

  @override
  void onInit() {
    super.onInit();
    scrollController.addListener(_onScroll);

    // Check for compatibility type from arguments
    final args = Get.arguments as Map<String, dynamic>?;
    if (args?['type'] == 'partner') {
      compatibilityType.value = 'partner';
    }

    loadCompatibilityData();
  }

  @override
  void onClose() {
    scrollController.removeListener(_onScroll);
    scrollController.dispose();
    super.onClose();
  }
}

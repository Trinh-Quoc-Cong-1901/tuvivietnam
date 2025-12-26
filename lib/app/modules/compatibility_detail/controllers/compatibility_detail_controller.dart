import 'package:get/get.dart';
import '../../../core/services/compatibility_couple_storage_service.dart';
import '../../../core/services/compatibility_partner_storage_service.dart';
import '../../../core/controllers/premium_controller.dart';
import '../../../core/services/compatibility_premium_service.dart';

class CompatibilityDetailController extends GetxController {
  var currentIndex = 0.obs;
  var isDropdownOpen = false.obs;
  final RxString compatibilityType = 'couple'.obs;
  final RxnInt selectedIndex = RxnInt();
  final RxString person1ImageUrl = ''.obs;
  final RxString person2ImageUrl = ''.obs;
  final RxString premiumKey = ''.obs;
  final RxBool isPremiumAccess = false.obs;
  final RxBool isUnlockingPremium = false.obs;

  final CompatibilityCoupleStorageService _coupleStorageService =
      CompatibilityCoupleStorageService.instance;
  final CompatibilityPartnerStorageService _partnerStorageService =
      CompatibilityPartnerStorageService.instance;

  final List<String> sections = [
    'Tình cảm & duyên phận',
    'Phong cách làm việc',
    'Sự nghiệp & tài chính',
    'Gia đạo & đời sống chung',
    'Duyên con cái',
    'Nghiệp duyên & hậu vận',
    'Lời khuyên',
  ];

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>?;
    if (args?['type'] == 'partner') {
      compatibilityType.value = 'partner';
    }
    if (args?['index'] is int) {
      selectedIndex.value = args?['index'] as int;
    }
    _initializePremiumKey();
    if (args != null && args['initialIndex'] != null) {
      // Adjust index because we removed "Tổng quan" (was index 0)
      // Now: index 1 from overview -> 0 in detail, index 2 -> 1, etc.
      int receivedIndex = args['initialIndex'] as int;
      currentIndex.value = receivedIndex - 1;

      // Ensure the index is within valid range
      if (currentIndex.value < 0) {
        currentIndex.value = 0;
      } else if (currentIndex.value >= sections.length) {
        currentIndex.value = sections.length - 1;
      }
    }

    _loadSelectedImages();
    _loadPremiumAccess();
  }

  void _initializePremiumKey() {
    final keyIndex = selectedIndex.value?.toString() ?? 'latest';
    premiumKey.value = '${compatibilityType.value}_$keyIndex';
  }

  void _loadPremiumAccess() {
    try {
      final unlocked =
          CompatibilityPremiumService.instance.isCompatibilityPremiumUnlocked(
        premiumKey.value,
      );
      isPremiumAccess.value = unlocked;
    } catch (e) {
      isPremiumAccess.value = false;
    }
  }

  Future<void> _loadSelectedImages() async {
    try {
      if (compatibilityType.value == 'partner') {
        final list = await _partnerStorageService.loadPartnersList();
        SavedPartnerData? data;
        final index = selectedIndex.value;
        if (index != null && index >= 0 && index < list.length) {
          data = list[index];
        } else if (list.isNotEmpty) {
          data = list.last;
        } else {
          data = await _partnerStorageService.loadPartnerData();
        }

        if (data != null) {
          person1ImageUrl.value =
              data.personOne.imageUrl ?? data.personOne.horoscopeData?.imageUrl ?? '';
          person2ImageUrl.value =
              data.personTwo.imageUrl ?? data.personTwo.horoscopeData?.imageUrl ?? '';
        }
      } else {
        final list = await _coupleStorageService.loadCouplesList();
        SavedCoupleData? data;
        final index = selectedIndex.value;
        if (index != null && index >= 0 && index < list.length) {
          data = list[index];
        } else if (list.isNotEmpty) {
          data = list.last;
        } else {
          data = await _coupleStorageService.loadCoupleData();
        }

        if (data != null) {
          person1ImageUrl.value =
              data.personOne.imageUrl ?? data.personOne.horoscopeData?.imageUrl ?? '';
          person2ImageUrl.value =
              data.personTwo.imageUrl ?? data.personTwo.horoscopeData?.imageUrl ?? '';
        }
      }
    } catch (e) {
      print('❌ Error loading compatibility images: $e');
    }
  }

  void nextSection() {
    if (currentIndex.value < sections.length - 1) {
      currentIndex.value++;
    }
  }

  void previousSection() {
    if (currentIndex.value > 0) {
      currentIndex.value--;
    }
  }

  void selectSection(int index) {
    currentIndex.value = index;
    isDropdownOpen.value = false;
  }

  void toggleDropdown() {
    isDropdownOpen.value = !isDropdownOpen.value;
  }

  Future<void> unlockPremiumForCompatibility() async {
    if (isPremiumAccess.value || isUnlockingPremium.value) {
      return;
    }

    isUnlockingPremium.value = true;
    try {
      final premiumController = PremiumController.instance;
      if (premiumController.hasPremiumLifetime) {
        isPremiumAccess.value = true;
        return;
      }

      if (premiumController.horoscopeSheetsCount <= 0) {
        return;
      }

      final apiSuccess = await _mockUsePremiumApi();
      if (!apiSuccess) {
        return;
      }

      final used = await premiumController.useHoroscopeSheet();
      if (!used) {
        return;
      }

      await CompatibilityPremiumService.instance.markCompatibilityAsPremium(
        premiumKey.value,
      );
      isPremiumAccess.value = true;
    } finally {
      isUnlockingPremium.value = false;
    }
  }

  Future<bool> _mockUsePremiumApi() async {
    await Future.delayed(const Duration(milliseconds: 600));
    return true;
  }
}

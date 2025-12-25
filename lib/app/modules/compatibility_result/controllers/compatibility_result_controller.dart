import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/services/compatibility_couple_storage_service.dart';
import '../../../core/services/compatibility_partner_storage_service.dart';

class CompatibilityResultController extends GetxController {
  RxInt selectedTab = 0.obs;
  late ScrollController scrollController;
  final RxBool showScrollToTop = false.obs;
  int? _selectedIndex;
  String? _lastArgsType;
  int? get selectedIndex => _selectedIndex;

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
      return coupleData.value?.personOne.imageUrl ??
          coupleData.value?.personOne.horoscopeData?.imageUrl;
    } else {
      return partnerData.value?.personOne.imageUrl ??
          partnerData.value?.personOne.horoscopeData?.imageUrl;
    }
  }

  String? get person2ImageUrl {
    if (compatibilityType.value == 'couple') {
      return coupleData.value?.personTwo.imageUrl ??
          coupleData.value?.personTwo.horoscopeData?.imageUrl;
    } else {
      return partnerData.value?.personTwo.imageUrl ??
          partnerData.value?.personTwo.horoscopeData?.imageUrl;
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
    if (scrollController.hasClients) {
      showScrollToTop.value = scrollController.offset > 200;
    }
  }

  void changeTab(int index) {
    selectedTab.value = index;
  }

  void overviewCompatibility() {
    Get.toNamed(
      '/compatibility-overview',
      arguments: {
        'type': compatibilityType.value,
        'index': selectedIndex,
      },
    );
  }

  /// Smart back navigation - phân biệt 2 trường hợp bằng cách khác
  void smartBackNavigation() {
    final targetRoute = '/compatibility-couple';
    final targetArgs = compatibilityType.value == 'partner'
        ? {'type': 'partner'}
        : {'type': 'couple'};
    var foundTarget = false;
    Get.until((route) {
      if (route.settings.name == targetRoute) {
        foundTarget = true;
        return true;
      }
      return false;
    });
    if (!foundTarget) {
      Get.toNamed(targetRoute, arguments: targetArgs);
    }
  }


  void scrollToTop() {
    if (scrollController.hasClients) {
      scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOut,
      );
    }
  }

  /// Load compatibility data from storage based on type
  Future<void> loadCompatibilityData() async {
    try {
      if (compatibilityType.value == 'couple') {
        final list = await _coupleStorageService.loadCouplesList();
        if (_selectedIndex != null &&
            _selectedIndex! >= 0 &&
            _selectedIndex! < list.length) {
          final data = list[_selectedIndex!];
          coupleData.value = data;
          print(
            '📊 Loaded couple data by index $_selectedIndex: ${data.personOne.name} + ${data.personTwo.name}',
          );
        } else if (list.isNotEmpty) {
          final data = list.last;
          coupleData.value = data;
          print(
            '📊 Loaded latest couple data: ${data.personOne.name} + ${data.personTwo.name}',
          );
        } else {
          final data = await _coupleStorageService.loadCoupleData();
          coupleData.value = data;
          print(
            '📊 Loaded single couple data: ${data?.personOne.name} + ${data?.personTwo.name}',
          );
        }
      } else {
        final list = await _partnerStorageService.loadPartnersList();
        if (_selectedIndex != null &&
            _selectedIndex! >= 0 &&
            _selectedIndex! < list.length) {
          final data = list[_selectedIndex!];
          partnerData.value = data;
          print(
            '📊 Loaded partner data by index $_selectedIndex: ${data.personOne.name} + ${data.personTwo.name}',
          );
        } else if (list.isNotEmpty) {
          final data = list.last;
          partnerData.value = data;
          print(
            '📊 Loaded latest partner data: ${data.personOne.name} + ${data.personTwo.name}',
          );
        } else {
          final data = await _partnerStorageService.loadPartnerData();
          partnerData.value = data;
          print(
            '📊 Loaded single partner data: ${data?.personOne.name} + ${data?.personTwo.name}',
          );
        }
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
    scrollController = ScrollController();
    scrollController.addListener(_onScroll);
  }

  @override
  void onReady() {
    super.onReady();
    syncFromArgs();
  }

  void syncFromArgs() {
    final args = Get.arguments as Map<String, dynamic>?;
    final nextType = args?['type'] == 'partner' ? 'partner' : 'couple';
    final dynamic rawIndex = args?['index'];
    final int? nextIndex = rawIndex is int ? rawIndex : null;

    final shouldReload =
        _lastArgsType != nextType || _selectedIndex != nextIndex;
    _lastArgsType = nextType;
    _selectedIndex = nextIndex;
    compatibilityType.value = nextType;

    if (shouldReload) {
      loadCompatibilityData();
    }
  }

  @override
  void onClose() {
    if (scrollController.hasClients) {
      scrollController.removeListener(_onScroll);
    }
    scrollController.dispose();
    super.onClose();
  }
}

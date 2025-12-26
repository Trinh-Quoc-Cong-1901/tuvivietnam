import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/models/horoscope_api_models.dart';
import '../../../core/services/image_download_service.dart';
import '../../../core/services/compatibility_couple_storage_service.dart';
import '../../../core/services/compatibility_partner_storage_service.dart';
import '../../../core/controllers/premium_controller.dart';
import '../../../core/services/compatibility_premium_service.dart';
import '../../../core/widgets/premium_usage_dialog.dart';

class CompatibilityResultController extends GetxController {
  RxInt selectedTab = 0.obs;
  late ScrollController scrollController;
  final RxBool showScrollToTop = false.obs;
  int? _selectedIndex;
  String? _lastArgsType;
  int? get selectedIndex => _selectedIndex;
  final RxBool isDownloading = false.obs;
  final RxInt cooldownSeconds = 0.obs;
  DateTime? _lastDownloadTime;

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

  HoroscopeItem? buildHoroscopeItemForTab(int tabIndex) {
    if (compatibilityType.value == 'couple') {
      final person = tabIndex == 0
          ? coupleData.value?.personOne
          : coupleData.value?.personTwo;
      if (person == null) return null;
      return HoroscopeItem(
        hoTen: person.name,
        gioiTinh: person.gender,
        ngaySinh: person.birthDate,
        gioSinh: person.birthHour,
        namXem: DateTime.now().year,
        data: person.horoscopeData?.horoscopeDetails,
        createdAt: DateTime.now().toIso8601String(),
        cachedImageUrl: person.imageUrl ?? person.horoscopeData?.imageUrl,
        isLunar: person.isLunar,
      );
    }

    final person = tabIndex == 0
        ? partnerData.value?.personOne
        : partnerData.value?.personTwo;
    if (person == null) return null;
    return HoroscopeItem(
      hoTen: person.name,
      gioiTinh: person.gender,
      ngaySinh: person.birthDate,
      gioSinh: person.birthHour,
      namXem: DateTime.now().year,
      data: person.horoscopeData?.horoscopeDetails,
      createdAt: DateTime.now().toIso8601String(),
      cachedImageUrl: person.imageUrl ?? person.horoscopeData?.imageUrl,
      isLunar: person.isLunar,
    );
  }

  Future<void> handleDownloadCurrentTab() async {
    try {
      await _safeHandleDownloadCurrentTab();
    } catch (e) {
      debugPrint('❌ [DOWNLOAD SAFE] Critical download error: $e');
      _handleDownloadFailure(e);
    }
  }

  Future<void> _safeHandleDownloadCurrentTab() async {
    final now = DateTime.now();
    if (isDownloading.value ||
        (_lastDownloadTime != null &&
            now.difference(_lastDownloadTime!).inSeconds < 3)) {
      debugPrint('Download already in progress or too soon after last download, ignoring tap');
      return;
    }

    final person = _getPersonForTab(selectedTab.value);
    final imageUrl = currentTabImageUrl;
    if (person == null || imageUrl == null || imageUrl.isEmpty) {
      Get.snackbar(
        'Thông báo',
        'Chưa có lá số để tải xuống. Vui lòng đợi lá số được tạo xong.',
        backgroundColor: Colors.orange,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 3),
      );
      return;
    }

    isDownloading.value = true;

    try {
      debugPrint('🚀 Starting download process...');
      await Future.delayed(const Duration(milliseconds: 100));

      final result = await ImageDownloadService.downloadHoroscopeImage(
        imageUrl: imageUrl,
        name: person.name,
        birthDate: person.birthDate,
        birthHour: person.birthHour,
      );

      if (result['success'] == true) {
        _lastDownloadTime = DateTime.now();
        _startCooldownTimer();

        ImageDownloadService.showSuccessDialog(
          title: 'Thành công!',
          message: result['message'] ?? 'Lá số đã được lưu thành công!',
          detailMessage: result['detailMessage'],
        );

        debugPrint('✅ Download completed successfully: ${result['savedPath']}');
      } else {
        throw Exception(result['message'] ?? 'Download failed');
      }
    } catch (e) {
      rethrow;
    } finally {
      isDownloading.value = false;
    }
  }

  void _handleDownloadFailure(dynamic error) {
    final errorMessage = _getDownloadErrorMessage(error);

    debugPrint('❌ [DOWNLOAD FAIL] $errorMessage');

    ImageDownloadService.showErrorDialog(
      title: 'Lỗi tải xuống',
      message: errorMessage,
    );

    isDownloading.value = false;
  }

  String _getDownloadErrorMessage(dynamic error) {
    final errorString = error.toString().toLowerCase();

    if (errorString.contains('permission') || errorString.contains('access')) {
      return 'Không có quyền truy cập bộ nhớ. Vui lòng cấp quyền trong Cài đặt.';
    } else if (errorString.contains('space') || errorString.contains('storage')) {
      return 'Không đủ dung lượng để lưu file. Vui lòng giải phóng bộ nhớ.';
    } else if (errorString.contains('network') || errorString.contains('connection')) {
      return 'Lỗi kết nối mạng. Vui lòng kiểm tra internet và thử lại.';
    } else if (errorString.contains('timeout')) {
      return 'Hết thời gian chờ tải xuống. Vui lòng thử lại.';
    } else if (errorString.contains('thư mục tải xuống')) {
      return 'Không thể truy cập thư mục Downloads. Vui lòng thử lại.';
    } else {
      return 'Không thể tải lá số về máy. Vui lòng thử lại sau.';
    }
  }

  void _startCooldownTimer() {
    const cooldownDuration = 3;
    cooldownSeconds.value = cooldownDuration;

    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 1));
      cooldownSeconds.value--;
      return cooldownSeconds.value > 0;
    });
  }

  dynamic _getPersonForTab(int tabIndex) {
    if (compatibilityType.value == 'couple') {
      return tabIndex == 0
          ? coupleData.value?.personOne
          : coupleData.value?.personTwo;
    }
    return tabIndex == 0
        ? partnerData.value?.personOne
        : partnerData.value?.personTwo;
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
    _handlePremiumAndNavigate();
  }

  String _getPremiumKey() {
    final keyIndex = selectedIndex?.toString() ?? 'latest';
    return '${compatibilityType.value}_$keyIndex';
  }

  String _getSheetDisplayName() {
    final person1Name = compatibilityType.value == 'couple'
        ? coupleData.value?.personOne.name
        : partnerData.value?.personOne.name;
    final person2Name = compatibilityType.value == 'couple'
        ? coupleData.value?.personTwo.name
        : partnerData.value?.personTwo.name;

    if (person1Name != null && person1Name.isNotEmpty &&
        person2Name != null && person2Name.isNotEmpty) {
      return '$person1Name - $person2Name';
    }
    if (person1Name != null && person1Name.isNotEmpty) {
      return person1Name;
    }
    if (person2Name != null && person2Name.isNotEmpty) {
      return person2Name;
    }
    return 'Tương hợp';
  }

  Future<void> _handlePremiumAndNavigate() async {
    final premiumKey = _getPremiumKey();
    final premiumService = CompatibilityPremiumService.instance;
    final isUnlocked =
        premiumService.isCompatibilityPremiumUnlocked(premiumKey);

    if (isUnlocked) {
      _navigateToOverview();
      return;
    }

    final premiumController = PremiumController.instance;
    switch (premiumController.premiumStatus) {
      case PremiumStatus.unlimited:
        await premiumService.markCompatibilityAsPremium(premiumKey);
        _navigateToOverview();
        break;
      case PremiumStatus.limited:
        final remainingSheets = premiumController.horoscopeSheetsCount;
        final confirmed = await PremiumUsageDialog.show(
          sheetName: _getSheetDisplayName(),
          remainingSheets: remainingSheets,
          onConfirm: () {},
          onCancel: () {},
        );
        if (confirmed != true) {
          _navigateToOverview();
          return;
        }
        final success = await premiumController.useHoroscopeSheet();
        if (success) {
          await premiumService.markCompatibilityAsPremium(premiumKey);
          _navigateToOverview();
        } else {
          debugPrint('❌ Failed to use premium sheet for compatibility');
        }
        break;
      case PremiumStatus.free:
        _navigateToOverview();
        break;
    }
  }

  void _navigateToOverview() {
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

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../widgets/logout_bottom_sheet.dart';
import '../../../core/widgets/premium_card_widget.dart';
import '../../../core/controllers/premium_controller.dart';
import '../../horoscope/controllers/horoscope_controller.dart';
import '../../../core/services/profile_storage_service.dart';

/// Profile Controller
/// Controller cho màn hình cá nhân
class ProfileController extends GetxController {
  // User info
  final userName = 'Nguyễn Thùy Trang'.obs;
  final userEmail = 'nttt3690@mail.com'.obs;
  final remainingFreeReadings = 12.obs;
  final premiumStatus = PremiumStatus.free.obs; // Trạng thái premium

  // Horoscope controller reference
  HoroscopeController? _horoscopeController;
  final ProfileStorageService _profileStorageService = ProfileStorageService.instance;

  @override
  void onInit() {
    super.onInit();
    loadUserInfo();
    _setupHoroscopeListener();
    // Load userName immediately
    _updateUserNameFromActiveSheet();
  }

  /// Setup listener for horoscope changes
  void _setupHoroscopeListener() {
    // Try to get horoscope controller if it's registered
    if (Get.isRegistered<HoroscopeController>()) {
      _horoscopeController = Get.find<HoroscopeController>();
      _updateUserNameFromActiveSheet();

      // Listen to active sheet changes
      ever(_horoscopeController!.activeSheet, (sheet) {
        _updateUserNameFromActiveSheet();
      });
    }
  }

  /// Update user name - prioritize edited profile data, fallback to active sheet
  Future<void> _updateUserNameFromActiveSheet() async {
    try {
      // Priority 1: Check if user has edited profile data
      final editedProfileData = await _profileStorageService.loadProfileData();
      if (editedProfileData != null && editedProfileData['name'] != null) {
        userName.value = editedProfileData['name'];
        return;
      }

      // Priority 2: Use active sheet name
      if (_horoscopeController?.activeSheet.value?.name != null) {
        userName.value = _horoscopeController!.activeSheet.value!.name;
        return;
      }

      // Priority 3: Fallback to default
      userName.value = 'Nguyễn Thùy Trang';
    } catch (e) {
      print('❌ Error updating user name: $e');
      // Fallback to active sheet or default
      if (_horoscopeController?.activeSheet.value?.name != null) {
        userName.value = _horoscopeController!.activeSheet.value!.name;
      } else {
        userName.value = 'Nguyễn Thùy Trang';
      }
    }
  }

  /// Refresh user name (call this when profile data changes)
  Future<void> refreshUserName() async {
    await _updateUserNameFromActiveSheet();
  }

  /// Load user information
  /// Tải thông tin người dùng
  void loadUserInfo() {
    // TODO: Load user info from API or local storage
  }

  /// Handle premium upgrade
  /// Xử lý nâng cấp premium
  void upgradeToPremium() {
    Get.snackbar(
      'Thông báo',
      'Chức năng nâng cấp Premium sẽ được cập nhật sớm!',
      snackPosition: SnackPosition.TOP,
    );
  }

  /// Handle state transition based on current status
  /// Xử lý chuyển đổi trạng thái dựa trên trạng thái hiện tại
  void handleStateTransition() {
    switch (premiumStatus.value) {
      case PremiumStatus.unlimited:
        // Vô hạn → Miễn phí
        premiumStatus.value = PremiumStatus.free;
        Get.snackbar(
          'Thông báo',
          'Đã chuyển sang trạng thái miễn phí',
          snackPosition: SnackPosition.TOP,
        );
        break;
      case PremiumStatus.free:
        // Miễn phí → Hữu hạn
        premiumStatus.value = PremiumStatus.limited;
        Get.snackbar(
          'Thông báo',
          'Đã nâng cấp lên tài khoản hữu hạn',
          snackPosition: SnackPosition.TOP,
        );
        break;
      case PremiumStatus.limited:
        // Hữu hạn → Vô hạn
        premiumStatus.value = PremiumStatus.unlimited;
        Get.snackbar(
          'Thông báo',
          'Đã nâng cấp lên tài khoản vô hạn',
          snackPosition: SnackPosition.TOP,
        );
        break;
    }
  }

  /// Navigate to profile details
  /// Điều hướng đến chi tiết profile
  void goToProfileDetails() {
    Get.toNamed('/profile-details');
  }

  /// Handle logout
  /// Xử lý đăng xuất
  void logout() {
    LogoutBottomSheet.show(onLogout: () {
      // TODO: Implement logout logic
      Get.snackbar(
        'Thành công',
        'Đã đăng xuất thành công!',
        snackPosition: SnackPosition.TOP,
      );
    });
  }

}
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../widgets/logout_bottom_sheet.dart';
import '../../../core/widgets/premium_card_widget.dart';

/// Profile Controller
/// Controller cho màn hình cá nhân
class ProfileController extends GetxController {
  // User info
  final userName = 'Nguyễn Thùy Trang'.obs;
  final userEmail = 'nttt3690@mail.com'.obs;
  final remainingFreeReadings = 12.obs;
  final premiumStatus = PremiumStatus.free.obs; // Trạng thái premium

  @override
  void onInit() {
    super.onInit();
    loadUserInfo();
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
    LogoutBottomSheet.show(
      onLogout: () {
        // TODO: Implement logout logic
        Get.snackbar(
          'Thành công',
          'Đã đăng xuất thành công!',
          snackPosition: SnackPosition.TOP,
        );
        Get.offAllNamed('/login');
      },
    );
  }
}

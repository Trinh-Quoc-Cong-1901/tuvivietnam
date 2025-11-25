import 'package:get/get.dart';

/// Login controller for authentication screen
/// Controller cho màn hình đăng nhập
class LoginController extends GetxController {
  // Loading state for buttons
  final isGoogleLoading = false.obs;
  final isAppleLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    // Initialize any required services
  }

  @override
  void onClose() {
    super.onClose();
  }

  /// Handle Google Sign In
  /// Xử lý đăng nhập bằng Google
  Future<void> signInWithGoogle() async {
    try {
      isGoogleLoading.value = true;

      // TODO: Implement Google Sign In
      await Future.delayed(const Duration(seconds: 2)); // Simulate API call

      // Navigate to main screen after successful login
      navigateToMainScreen();
    } catch (e) {
      // Handle error
      Get.snackbar(
        'Lỗi đăng nhập',
        'Không thể đăng nhập bằng Google. Vui lòng thử lại.',
        snackPosition: SnackPosition.TOP,
      );
    } finally {
      isGoogleLoading.value = false;
    }
  }

  /// Handle Apple Sign In
  /// Xử lý đăng nhập bằng Apple
  Future<void> signInWithApple() async {
    try {
      isAppleLoading.value = true;

      // TODO: Implement Apple Sign In
      await Future.delayed(const Duration(seconds: 2)); // Simulate API call

      // Navigate to main screen after successful login
      navigateToMainScreen();
    } catch (e) {
      // Handle error
      Get.snackbar(
        'Lỗi đăng nhập',
        'Không thể đăng nhập bằng Apple. Vui lòng thử lại.',
        snackPosition: SnackPosition.TOP,
      );
    } finally {
      isAppleLoading.value = false;
    }
  }

  /// Navigate to registration screen
  /// Điều hướng tới màn đăng ký
  void navigateToRegister() {
    // TODO: Navigate to register screen
    Get.toNamed('/register');
  }

  /// Navigate to main screen after successful login
  /// Điều hướng tới màn chính sau khi đăng nhập thành công
  void navigateToMainScreen() {
    // TODO: Navigate to main/home screen
    Get.offAllNamed('/main');
  }

  /// Navigate to login screen (for existing users)
  /// Điều hướng tới màn đăng nhập (cho người dùng đã có tài khoản)
  void navigateToLoginScreen() {
    // TODO: Navigate to traditional login screen with email/password
    Get.toNamed('/traditional-login');
  }
}
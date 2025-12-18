import 'package:get/get.dart';
import '../../../core/services/storage_service.dart';

/// Login controller for authentication screen
/// Controller cho màn hình đăng nhập
class LoginController extends GetxController {
  // Loading state for buttons
  final isGoogleLoading = false.obs;
  final isAppleLoading = false.obs;
  final isZaloLoading = false.obs;

  // Mode toggle between sign in and sign up
  final isSignUpMode = false.obs;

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

      // Save login status with fake token
      await StorageService.saveLoginData('google_fake_token_123');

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

      // Save login status with fake token
      await StorageService.saveLoginData('apple_fake_token_456');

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

  /// Handle Zalo Sign In
  /// Xử lý đăng nhập bằng Zalo
  Future<void> signInWithZalo() async {
    try {
      isZaloLoading.value = true;

      // TODO: Implement Zalo Sign In
      await Future.delayed(const Duration(seconds: 2)); // Simulate API call

      // Save login status with fake token
      await StorageService.saveLoginData('zalo_fake_token_789');

      // Navigate to main screen after successful login
      navigateToMainScreen();
    } catch (e) {
      // Handle error
      Get.snackbar(
        'Lỗi đăng nhập',
        'Không thể đăng nhập bằng Zalo. Vui lòng thử lại.',
        snackPosition: SnackPosition.TOP,
      );
    } finally {
      isZaloLoading.value = false;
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
    // Check if this is first time login after onboarding
    if (StorageService.isFirstTimeLogin) {
      print('🎯 First time login detected, navigating to horoscope create...');
      // Mark first login as completed and navigate to horoscope create
      StorageService.markFirstLoginCompleted();
      Get.offAllNamed('/horoscope-create');
    } else {
      print('🏠 Returning user login, navigating to main screen...');
      Get.offAllNamed('/main');
    }
  }

  /// Toggle between sign in and sign up mode
  /// Chuyển đổi giữa chế độ đăng nhập và đăng ký
  void toggleMode() {
    isSignUpMode.value = !isSignUpMode.value;
  }

  /// Navigate to login screen (for existing users)
  /// Điều hướng tới màn đăng nhập (cho người dùng đã có tài khoản)
  void navigateToLoginScreen() {
    // TODO: Navigate to traditional login screen with email/password
    Get.toNamed('/traditional-login');
  }
}
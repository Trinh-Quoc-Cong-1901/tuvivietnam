import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/services/device_registration_service.dart';
import '../../../core/config/app_config.dart';
import 'package:http/http.dart' as http;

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

      final googleSignIn = GoogleSignIn();
      await FirebaseAuth.instance.signOut();
      await googleSignIn.signOut();

      final googleUser = await googleSignIn.signIn();
      if (googleUser == null) {
        return;
      }

      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await FirebaseAuth.instance.signInWithCredential(credential);
      final user = userCredential.user;
      final idTokenResult = await user?.getIdTokenResult();
      final idToken = idTokenResult?.token;

      if (idToken == null) {
        throw Exception('Missing Firebase ID token');
      }

      debugPrint('Google sign-in user info:');
      debugPrint('  uid: ${user?.uid}');
      debugPrint('  email: ${user?.email}');
      debugPrint('  displayName: ${user?.displayName}');
      debugPrint('  phoneNumber: ${user?.phoneNumber}');
      debugPrint('  photoURL: ${user?.photoURL}');
      debugPrint('  isAnonymous: ${user?.isAnonymous}');
      debugPrint('  emailVerified: ${user?.emailVerified}');
      debugPrint('  providerData: ${user?.providerData.map((p) => p.providerId).toList()}');
      debugPrint('  creationTime: ${user?.metadata.creationTime}');
      debugPrint('  lastSignInTime: ${user?.metadata.lastSignInTime}');
      debugPrint('  tenantId: ${user?.tenantId}');
      debugPrint('  idTokenIssuedAt: ${idTokenResult?.issuedAtTime}');
      debugPrint('  idTokenExpiration: ${idTokenResult?.expirationTime}');
      debugPrint('  idTokenSignInProvider: ${idTokenResult?.signInProvider}');
      debugPrint('  idTokenClaims: ${idTokenResult?.claims}');
      debugPrint('  idToken: $idToken');
      debugPrint('  credentialProviderId: ${userCredential.credential?.providerId}');
      debugPrint('  additionalInfoIsNewUser: ${userCredential.additionalUserInfo?.isNewUser}');
      debugPrint('  additionalInfoProviderId: ${userCredential.additionalUserInfo?.providerId}');
      debugPrint('  additionalInfoUsername: ${userCredential.additionalUserInfo?.username}');
      debugPrint('  additionalInfoProfile: ${userCredential.additionalUserInfo?.profile}');

      final backendToken = await _exchangeTokenWithBackend(idToken);

      // Save login status with backend token if present, otherwise Firebase token
      await StorageService.saveLoginData(backendToken ?? idToken);

      // Register device with Google account info
      await _registerDeviceWithGoogle(user);

      // Navigate to main screen after successful login
      navigateToMainScreen();
    } catch (e, stackTrace) {
      // Log error for debugging
      debugPrint('Google sign-in failed: $e');
      debugPrint('Stack trace: $stackTrace');
      Get.snackbar(
        'Lỗi đăng nhập',
        'Không thể đăng nhập bằng Google.\n$e',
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

  /// Register device với Google account info
  Future<void> _registerDeviceWithGoogle(User? user) async {
    if (user == null) {
      debugPrint('⚠️ No user provided for device registration');
      return;
    }

    try {
      debugPrint('📱 Registering device with Google account from login...');

      final success = await DeviceRegistrationService.registerDeviceWithGoogle(user);
      if (success) {
        debugPrint('✅ Device registration with Google successful from login');
      } else {
        debugPrint('⚠️ Device registration with Google failed from login');
      }
    } catch (e) {
      debugPrint('❌ Error during Google device registration from login: $e');
      // Don't block login flow if device registration fails
    }
  }

  Future<String?> _exchangeTokenWithBackend(String idToken) async {
    final url = Uri.parse('${AppConfig.authBaseUrl}/api/auth/exchange');
    try {
      final response = await http.post(
        url,
        headers: {
          'accept': 'application/json',
          'Authorization': 'Bearer $idToken',
        },
      );

      debugPrint('Backend exchange status: ${response.statusCode}');
      debugPrint('Backend exchange body: ${response.body}');

      if (response.statusCode < 200 || response.statusCode >= 300) {
        return null;
      }

      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        return decoded['token'] as String? ?? decoded['access_token'] as String?;
      }

      return null;
    } catch (e, stackTrace) {
      debugPrint('Backend exchange failed: $e');
      debugPrint('Backend exchange stack: $stackTrace');
      return null;
    }
  }

  /// Refresh access token using refresh token
  /// Làm mới access token bằng refresh token
  Future<Map<String, dynamic>?> refreshToken(String refreshToken, {Duration? timeout}) async {
    final url = Uri.parse('${AppConfig.authBaseUrl}/auth/refresh');
    final requestTimeout = timeout ?? const Duration(seconds: 15);

    debugPrint('🔄 Starting refresh token request...');
    debugPrint('📍 URL: $url');
    debugPrint('⏱️ Timeout: ${requestTimeout.inSeconds}s');

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'refresh_token': refreshToken,
        }),
      ).timeout(
        requestTimeout,
        onTimeout: () {
          debugPrint('⏰ Refresh token request timed out after ${requestTimeout.inSeconds}s');
          throw Exception('Request timeout after ${requestTimeout.inSeconds} seconds');
        },
      );

      debugPrint('✅ Refresh token response received');
      debugPrint('📊 Status code: ${response.statusCode}');
      debugPrint('📝 Response body: ${response.body}');

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          debugPrint('🎉 Refresh token successful');
          return decoded;
        } else {
          debugPrint('❌ Invalid response format: not a Map');
        }
      } else {
        debugPrint('❌ Bad status code: ${response.statusCode}');
        debugPrint('📄 Response: ${response.body}');
      }

      return null;
    } on Exception catch (e) {
      if (e.toString().contains('timeout') || e.toString().contains('TimeoutException')) {
        debugPrint('⏰ Request timeout: $e');
      } else if (e.toString().contains('SocketException') || e.toString().contains('HandshakeException')) {
        debugPrint('🌐 Network error: $e');
      } else {
        debugPrint('❌ Other error: $e');
      }
      rethrow; // Rethrow to preserve the original exception for caller
    } catch (e, stackTrace) {
      debugPrint('💥 Unexpected error: $e');
      debugPrint('📍 Stack trace: $stackTrace');
      return null;
    }
  }

  /// Refresh current user's token
  /// Làm mới token của người dùng hiện tại
  Future<bool> refreshCurrentUserToken() async {
    try {
      final currentRefreshToken = await StorageService.getRefreshToken();
      if (currentRefreshToken == null || currentRefreshToken.isEmpty) {
        debugPrint('No refresh token found');
        return false;
      }

      final response = await refreshToken(currentRefreshToken);
      if (response != null) {
        // Save new tokens
        final newAccessToken = response['access_token'] as String?;
        final newRefreshToken = response['refresh_token'] as String?;

        if (newAccessToken != null) {
          await StorageService.saveLoginData(newAccessToken);
          if (newRefreshToken != null) {
            await StorageService.saveRefreshToken(newRefreshToken);
          }

          debugPrint('Token refreshed successfully');
          return true;
        }
      }

      return false;
    } catch (e, stackTrace) {
      debugPrint('Failed to refresh current user token: $e');
      debugPrint('Stack trace: $stackTrace');
      return false;
    }
  }

  /// Test refresh token API với refresh token cụ thể
  /// Test the refresh token API with a specific refresh token
  Future<void> testRefreshTokenAPI({
    String? testRefreshToken,
    Duration? timeout,
  }) async {
    try {
      String? tokenToTest = testRefreshToken;
      final testTimeout = timeout ?? const Duration(seconds: 30);

      // Nếu không cung cấp token test, sử dụng token hiện tại
      if (tokenToTest == null) {
        tokenToTest = await StorageService.getRefreshToken();
        if (tokenToTest == null) {
          debugPrint('❌ No refresh token available for testing');
          Get.snackbar(
            '❌ Test Failed',
            'Không có refresh token để test. Vui lòng đăng nhập trước.',
            snackPosition: SnackPosition.TOP,
            backgroundColor: Get.theme.colorScheme.error.withOpacity(0.1),
          );
          return;
        }
      }

      debugPrint('🧪 Testing refresh token API...');
      debugPrint('🔑 Using refresh token: ${tokenToTest.substring(0, 20)}...');
      debugPrint('⏱️ Test timeout: ${testTimeout.inSeconds}s');
      debugPrint('🌐 Server: ${AppConfig.authBaseUrl}');

      Get.snackbar(
        '🧪 Testing',
        'Đang test API refresh token với timeout ${testTimeout.inSeconds}s...',
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 3),
        backgroundColor: Get.theme.colorScheme.primary.withOpacity(0.1),
      );

      final response = await refreshToken(tokenToTest, timeout: testTimeout);

      if (response != null) {
        debugPrint('✅ Refresh token API test successful!');
        debugPrint('📋 Response keys: ${response.keys.toList()}');

        final newAccessToken = response['access_token'] as String?;
        final newRefreshToken = response['refresh_token'] as String?;

        Get.snackbar(
          '✅ Test Thành Công',
          'API refresh token hoạt động tốt!\n'
          'Access token: ${newAccessToken != null ? "✓" : "✗"}\n'
          'Refresh token: ${newRefreshToken != null ? "✓" : "✗"}\n'
          'Timeout: ${testTimeout.inSeconds}s',
          snackPosition: SnackPosition.TOP,
          duration: const Duration(seconds: 5),
          backgroundColor: Get.theme.colorScheme.surface,
        );

        // Log chi tiết response
        if (newAccessToken != null) {
          debugPrint('🔑 New access token: ${newAccessToken.substring(0, 20)}...');
        }
        if (newRefreshToken != null) {
          debugPrint('🔄 New refresh token: ${newRefreshToken.substring(0, 20)}...');
        }

      } else {
        debugPrint('❌ Refresh token API test failed - null response!');
        Get.snackbar(
          '❌ Test Thất Bại',
          'API refresh token trả về null response. Kiểm tra:\n'
          '• Server có đang chạy không?\n'
          '• Refresh token có hợp lệ không?\n'
          '• Network connection\n'
          'Xem log để biết thêm chi tiết.',
          snackPosition: SnackPosition.TOP,
          duration: const Duration(seconds: 8),
          backgroundColor: Get.theme.colorScheme.error.withOpacity(0.1),
        );
      }
    } on Exception catch (e) {
      String errorType = 'Unknown';
      String errorMessage = e.toString();
      String userMessage = 'Lỗi không xác định';

      if (errorMessage.contains('timeout') || errorMessage.contains('TimeoutException')) {
        errorType = 'Timeout';
        userMessage = 'Server không phản hồi trong ${timeout?.inSeconds ?? 30}s\n'
            'Có thể server chậm hoặc network không ổn định';
      } else if (errorMessage.contains('SocketException')) {
        errorType = 'Network';
        userMessage = 'Không thể kết nối đến server\n'
            'Kiểm tra network và server URL';
      } else if (errorMessage.contains('HandshakeException')) {
        errorType = 'SSL/TLS';
        userMessage = 'Lỗi SSL/TLS khi kết nối';
      } else if (errorMessage.contains('FormatException')) {
        errorType = 'Format';
        userMessage = 'Lỗi định dạng dữ liệu từ server';
      }

      debugPrint('💥 [$errorType] Test refresh token API error: $e');
      Get.snackbar(
        '💥 Test Error ($errorType)',
        userMessage,
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 8),
        backgroundColor: Get.theme.colorScheme.error.withOpacity(0.1),
      );
    } catch (e, stackTrace) {
      debugPrint('💥 Unexpected test error: $e');
      debugPrint('📍 Stack trace: $stackTrace');
      Get.snackbar(
        '💥 Unexpected Error',
        'Lỗi bất ngờ: ${e.toString()}\n'
        'Xem console để biết thêm chi tiết.',
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 5),
        backgroundColor: Get.theme.colorScheme.error.withOpacity(0.1),
      );
    }
  }

  /// Test connection đến server auth
  /// Test connection to auth server
  Future<void> testServerConnection({Duration? timeout}) async {
    final testTimeout = timeout ?? const Duration(seconds: 10);

    try {
      debugPrint('🌐 Testing server connection...');
      debugPrint('📍 Server: ${AppConfig.authBaseUrl}');

      Get.snackbar(
        '🌐 Testing Connection',
        'Đang kiểm tra kết nối đến server...',
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 2),
      );

      final response = await http.get(
        Uri.parse('${AppConfig.authBaseUrl}/'),
        headers: {'Accept': 'application/json'},
      ).timeout(testTimeout);

      debugPrint('✅ Server connection successful');
      debugPrint('📊 Status: ${response.statusCode}');

      Get.snackbar(
        '✅ Connection OK',
        'Server phản hồi với status ${response.statusCode}',
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 3),
        backgroundColor: Get.theme.colorScheme.surface,
      );

    } on Exception catch (e) {
      debugPrint('❌ Server connection failed: $e');
      String userMessage = 'Không thể kết nối đến server auth';

      if (e.toString().contains('timeout')) {
        userMessage = 'Server không phản hồi trong ${testTimeout.inSeconds}s';
      }

      Get.snackbar(
        '❌ Connection Failed',
        userMessage,
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 5),
        backgroundColor: Get.theme.colorScheme.error.withOpacity(0.1),
      );
    }
  }
}

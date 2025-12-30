import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../../core/services/horoscope_api_service.dart';
import '../../../core/models/horoscope_api_models.dart';

/// Service for handling horoscope creation and image generation
class HoroscopeCreationService {

  /// Create horoscope with single API call (no retry/complex state)
  static Future<HoroscopeCreationResult> createHoroscopeSimple({
    required String name,
    required String gender,
    required DateTime birthDate,
    required String birthHour,
    required int viewYear,
  }) async {
    debugPrint('🚀 [CREATION SERVICE] Starting horoscope creation...');

    if (name.isEmpty || gender.isEmpty) {
      return HoroscopeCreationResult.error('Thiếu thông tin để tạo lá số');
    }

    try {
      final apiService = HoroscopeApiService();
      final input = HoroscopeInput(
        deviceId: HoroscopeApiService.generateDeviceId(),
        hoTen: name,
        gioiTinh: gender,
        namXem: viewYear,
        dlNgay: birthDate.day,
        dlThang: birthDate.month,
        dlNam: birthDate.year,
        dlGio: HoroscopeApiService.getHourFromString(birthHour),
        dlPhut: HoroscopeApiService.getMinuteFromString(birthHour),
      );

      debugPrint('📋 [CREATION SERVICE] API Input: ${input.toJson()}');

      final response = await apiService.createHoroscope(input)
          .timeout(const Duration(seconds: 30));

      if (response.success && response.data?.imageUrl != null) {
        debugPrint('✅ [CREATION SERVICE] Horoscope created successfully');
        return HoroscopeCreationResult.success(
          imageUrl: response.data!.imageUrl!,
          horoscopeDetails: response.data!.horoscopeDetails ?? {},
          inputSummary: response.data!.inputSummary ?? {},
          response: response,
        );
      } else {
        final errorMsg = response.message ?? 'Không thể tạo lá số';
        debugPrint('❌ [CREATION SERVICE] API failed: $errorMsg');
        return HoroscopeCreationResult.error(errorMsg);
      }
    } catch (e) {
      final errorMsg = _getUserFriendlyErrorMessage(e);
      debugPrint('❌ [CREATION SERVICE] Error: $e');
      return HoroscopeCreationResult.error(errorMsg);
    }
  }

  /// Create horoscope with retry logic
  static Future<HoroscopeCreationResult> createHoroscopeWithRetry({
    required String name,
    required String gender,
    required DateTime birthDate,
    required String birthHour,
    required int viewYear,
    int maxRetries = 3,
    Function(int)? onRetry,
  }) async {
    debugPrint('🔄 [CREATION SERVICE] Starting horoscope creation with retry...');

    for (int i = 0; i < maxRetries; i++) {
      try {
        final result = await createHoroscopeSimple(
          name: name,
          gender: gender,
          birthDate: birthDate,
          birthHour: birthHour,
          viewYear: viewYear,
        );

        if (result.success) {
          debugPrint('✅ [CREATION SERVICE] Success on attempt ${i + 1}');
          return result;
        } else {
          // If it's the last attempt, return the error
          if (i >= maxRetries - 1) {
            debugPrint('❌ [CREATION SERVICE] Final attempt failed');
            return result;
          }
          debugPrint('⚠️ [CREATION SERVICE] Attempt ${i + 1} failed: ${result.errorMessage}');
        }
      } catch (e) {
        debugPrint('🔄 [CREATION SERVICE] Attempt ${i + 1} failed: $e');

        if (i < maxRetries - 1) {
          // Wait with exponential backoff
          final delay = Duration(seconds: (i + 1) * 2);
          debugPrint('⏳ [CREATION SERVICE] Waiting ${delay.inSeconds}s before retry...');
          await Future.delayed(delay);
          onRetry?.call(i + 1);
        } else {
          // Final attempt failed
          final errorMsg = _getUserFriendlyErrorMessage(e);
          return HoroscopeCreationResult.error(errorMsg);
        }
      }
    }

    return HoroscopeCreationResult.error('Không thể tạo lá số sau $maxRetries lần thử');
  }

  /// Create fresh horoscope image (refresh functionality)
  static Future<HoroscopeCreationResult> createFreshHoroscope({
    required String name,
    required String gender,
    required DateTime birthDate,
    required String birthHour,
    required int viewYear,
  }) async {
    debugPrint('🔄 [CREATION SERVICE] Creating fresh horoscope image...');

    if (name.isEmpty || gender.isEmpty) {
      return HoroscopeCreationResult.error(
          'Không đủ thông tin để tạo lá số mới. Vui lòng thử lại từ màn hình chính.');
    }

    try {
      debugPrint('🚀 [CREATION SERVICE] Starting fresh API call...');

      final apiService = HoroscopeApiService();
      final input = HoroscopeInput(
        deviceId: HoroscopeApiService.generateDeviceId(),
        hoTen: name,
        gioiTinh: gender,
        namXem: viewYear,
        dlNgay: birthDate.day,
        dlThang: birthDate.month,
        dlNam: birthDate.year,
        dlGio: HoroscopeApiService.getHourFromString(birthHour),
        dlPhut: HoroscopeApiService.getMinuteFromString(birthHour),
      );

      final response = await apiService.createHoroscope(input);

      if (response.success && response.data?.imageUrl != null) {
        debugPrint('✅ [CREATION SERVICE] Fresh horoscope created: ${response.data!.imageUrl}');
        return HoroscopeCreationResult.success(
          imageUrl: response.data!.imageUrl!,
          horoscopeDetails: response.data!.horoscopeDetails ?? {},
          inputSummary: response.data!.inputSummary ?? {},
          response: response,
        );
      } else {
        return HoroscopeCreationResult.error('API returned no image URL');
      }
    } catch (e) {
      debugPrint('❌ [CREATION SERVICE] Fresh horoscope creation failed: $e');
      return HoroscopeCreationResult.error(
          'Không thể tạo lá số mới. Vui lòng thử lại.');
    }
  }

  /// Test horoscope API with sample data
  static Future<HoroscopeCreationResult> testHoroscopeAPI() async {
    debugPrint('🧪 [CREATION SERVICE] Testing Horoscope API...');

    try {
      final result = await createHoroscopeSimple(
        name: 'Test User',
        gender: 'Nam',
        birthDate: DateTime(1990, 6, 15),
        birthHour: 'Ngọ (11h-13h)',
        viewYear: 2024,
      );

      if (result.success) {
        debugPrint('✅ [CREATION SERVICE] API test successful!');
      } else {
        debugPrint('❌ [CREATION SERVICE] API test failed: ${result.errorMessage}');
      }

      return result;
    } catch (e) {
      debugPrint('💥 [CREATION SERVICE] API test error: $e');
      return HoroscopeCreationResult.error('Test error: $e');
    }
  }

  /// Get user-friendly error message
  static String _getUserFriendlyErrorMessage(dynamic error) {
    final errorString = error.toString().toLowerCase();

    if (errorString.contains('timeout')) {
      return 'Hết thời gian chờ - vui lòng thử lại';
    } else if (errorString.contains('network') || errorString.contains('connection')) {
      return 'Lỗi kết nối mạng - kiểm tra internet';
    } else if (errorString.contains('cache') || errorString.contains('database')) {
      return 'Lỗi hệ thống tạm thời - đang khắc phục';
    } else if (errorString.contains('permission')) {
      return 'Lỗi quyền truy cập - vui lòng thử lại';
    } else {
      return 'Không thể tạo lá số - vui lòng thử lại sau';
    }
  }
}

/// Result class for horoscope creation operations
class HoroscopeCreationResult {
  final bool success;
  final String? errorMessage;
  final String? imageUrl;
  final Map<String, dynamic>? horoscopeDetails;
  final Map<String, dynamic>? inputSummary;
  final HoroscopeResponse? response;

  HoroscopeCreationResult._({
    required this.success,
    this.errorMessage,
    this.imageUrl,
    this.horoscopeDetails,
    this.inputSummary,
    this.response,
  });

  factory HoroscopeCreationResult.success({
    required String imageUrl,
    required Map<String, dynamic> horoscopeDetails,
    required Map<String, dynamic> inputSummary,
    required HoroscopeResponse response,
  }) {
    return HoroscopeCreationResult._(
      success: true,
      imageUrl: imageUrl,
      horoscopeDetails: horoscopeDetails,
      inputSummary: inputSummary,
      response: response,
    );
  }

  factory HoroscopeCreationResult.error(String message) {
    return HoroscopeCreationResult._(
      success: false,
      errorMessage: message,
    );
  }
}
import 'dart:convert';
import 'dart:math';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../models/horoscope_api_models.dart';
import '../config/app_config.dart';
import 'storage_service.dart';

/// Service for handling horoscope API calls
class HoroscopeApiService {
  static String get _baseUrl => AppConfig.horoscopeImageApiUrl;

  /// Get auth token from storage
  static String _getAuthToken() {
    final token = StorageService.userToken;
    return token != null ? 'Bearer $token' : '';
  }

  /// Generate horoscope chart image
  Future<HoroscopeResponse> createHoroscope(HoroscopeInput input) async {
    try {
      debugPrint('🚀 Sending horoscope request to new API: ${json.encode(input.toJson())}');

      final dio = Dio();
      final response = await dio.post(
        '$_baseUrl/api/laso/create',
        data: input.toJson(),
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Accept': '*/*',
            'Authorization': _getAuthToken(),
          },
          sendTimeout: Duration(milliseconds: AppConfig.apiTimeout),
          receiveTimeout: Duration(milliseconds: AppConfig.apiTimeout),
        ),
      );

      debugPrint('📡 Response status: ${response.statusCode}');
      debugPrint('📡 Response body: ${response.data}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = response.data as Map<String, dynamic>;
        debugPrint('🟢 API SUCCESS - Response data: ${json.encode(responseData)}');

        if (responseData['data'] != null) {
          debugPrint('🔍 DEBUG - Inner data keys: ${responseData['data'].keys}');

          // Look for laso.api_response.data structure
          if (responseData['data']['laso'] != null) {
            debugPrint('🔍 DEBUG - Found laso data');
            final lasoData = responseData['data']['laso'];
            if (lasoData['api_response'] != null) {
              debugPrint('🔍 DEBUG - Found api_response data');
              final apiResponse = lasoData['api_response'];
              if (apiResponse['data'] != null) {
                debugPrint('🔍 DEBUG - api_response.data keys: ${apiResponse['data'].keys}');
              }
            }
          }

          // Try to find image URL in different possible locations
          String? imageUrl;

          // Method 1: Direct in data
          imageUrl = responseData['data']['image_url'] as String?;

          // Method 2: In laso.api_response.data if direct not found
          if (imageUrl == null && responseData['data']['laso'] != null) {
            final lasoData = responseData['data']['laso'];
            if (lasoData['api_response'] != null) {
              final apiResponse = lasoData['api_response'];
              if (apiResponse['data'] != null) {
                imageUrl = apiResponse['data']['image_url'] as String?;
              }
            }
          }

          debugPrint('🔍 DEBUG - Image URL found: $imageUrl');

          // Check if we need to construct image URL from other data
          if (imageUrl == null) {
            debugPrint('⚠️ No image_url found in response - new API might not provide direct image URLs');
            // For now, we'll continue with the response parsing even without image URL
            // This allows the horoscope data to be processed correctly
          } else if (imageUrl.isNotEmpty && imageUrl.startsWith('http')) {
            debugPrint('✅ Image URL looks valid: $imageUrl');
          } else {
            debugPrint('⚠️ WARNING - Image URL present but invalid format: $imageUrl');
          }
        }

        return HoroscopeResponse.fromJson(responseData);
      } else {
        debugPrint('❌ API Error: ${response.statusCode} - ${response.data}');
        return HoroscopeResponse(
          success: false,
          message: 'API Error: ${response.statusCode}',
        );
      }
    } catch (e) {
      debugPrint('❌ Error creating horoscope: $e');
      return HoroscopeResponse(
        success: false,
        message: 'Error: $e',
      );
    }
  }

  /// Convert hour string to hour number (for API) - giờ bắt đầu + 30 phút
  static int getHourFromString(String hourString) {
    switch (hourString) {
      case 'Tý sớm (0h-1h)':
        return 0;  // 00:30
      case 'Tý khuya (23h-0h)':
        return 23; // 23:30
      case 'Tý (23h-1h)': // Backward compatibility
        return 23; // 23:30
      case 'Sửu (1h-3h)':
        return 2;  // 02:30
      case 'Dần (3h-5h)':
        return 4;  // 04:30
      case 'Mão (5h-7h)':
        return 6;  // 06:30
      case 'Thìn (7h-9h)':
        return 8;  // 08:30
      case 'Tỵ (9h-11h)':
        return 10;  // 10:30
      case 'Ngọ (11h-13h)':
        return 12; // 12:30
      case 'Mùi (13h-15h)':
        return 14; // 14:30
      case 'Thân (15h-17h)':
        return 16; // 16:30
      case 'Dậu (17h-19h)':
        return 18; // 18:30
      case 'Tuất (19h-21h)':
        return 20; // 20:30
      case 'Hợi (21h-23h)':
        return 22; // 22:30
      default:
        return 12;
    }
  }

  /// Convert hour string to minute (always 30 for middle of time range)
  static int getMinuteFromString(String hourString) {
    // Default to 30 minutes (middle of time range)
    return 30;
  }

  /// Convert hour string to formatted time display (HH:MM)
  static String getFormattedTimeFromString(String hourString) {
    final hour = getHourFromString(hourString);
    final minute = getMinuteFromString(hourString);
    return '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
  }

  /// Determine location based on birth year
  static String? getLocation(int birthYear) {
    if (birthYear >= 1945 && birthYear <= 1975) {
      return "north"; // Default to north for required years
    }
    return null;
  }

  /// Generate device ID for API request
  static String generateDeviceId() {
    final random = Random();
    final randomNumber = random.nextInt(999999) + 100000; // 6 digit number
    return 'device_$randomNumber';
  }

  /// Generate horoscope overview (Tổng quan) content
  Future<TongQuanResponse> generateTongQuan(int lasoId, Map<String, dynamic> apiData) async {
    try {
      debugPrint('🚀 Sending tổng quan request - laso_id: $lasoId, api_data: ${json.encode(apiData)}');

      final dio = Dio();
      final requestData = {
        'laso_id': lasoId,
        'api_data': apiData,
      };

      final response = await dio.post(
        '$_baseUrl/api/laso/generate-tongquan',
        data: requestData,
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Accept': '*/*',
            'Authorization': _getAuthToken(),
          },
          sendTimeout: Duration(milliseconds: AppConfig.apiTimeout),
          receiveTimeout: Duration(milliseconds: AppConfig.apiTimeout),
        ),
      );

      debugPrint('📡 Tổng quan response status: ${response.statusCode}');
      debugPrint('📡 Tổng quan response body: ${response.data}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = response.data as Map<String, dynamic>;
        debugPrint('🟢 Tổng quan API SUCCESS - Response data: ${json.encode(responseData)}');
        return TongQuanResponse.fromJson(responseData);
      } else {
        debugPrint('❌ Tổng quan API Error: ${response.statusCode} - ${response.data}');
        return TongQuanResponse(
          success: false,
          message: 'API Error: ${response.statusCode}',
        );
      }
    } catch (e) {
      debugPrint('❌ Error generating tổng quan: $e');
      return TongQuanResponse(
        success: false,
        message: 'Error: $e',
      );
    }
  }

  /// Test horoscope API with sample data
  static Future<HoroscopeResponse> testHoroscopeAPI() async {
    debugPrint('🧪 Testing new Horoscope API...');

    final service = HoroscopeApiService();
    final input = HoroscopeInput(
      deviceId: generateDeviceId(),
      hoTen: 'Nguyen Van A',
      gioiTinh: 'Nam',
      namXem: 2024,
      dlNgay: 15,
      dlThang: 6,
      dlNam: 1990,
      dlGio: 10,
      dlPhut: 30,
    );

    debugPrint('📋 Test input data: ${json.encode(input.toJson())}');
    debugPrint('🌐 API URL: ${AppConfig.horoscopeImageApiUrl}/api/laso/create');

    try {
      final response = await service.createHoroscope(input);

      if (response.success) {
        debugPrint('✅ API test successful!');
        debugPrint('📊 Response data: ${json.encode(response.toJson())}');
      } else {
        debugPrint('❌ API test failed: ${response.message}');
      }

      return response;
    } catch (e) {
      debugPrint('💥 API test error: $e');
      return HoroscopeResponse(
        success: false,
        message: 'Test error: $e',
      );
    }
  }
}
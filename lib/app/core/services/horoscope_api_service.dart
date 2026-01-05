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

  /// Get full horoscope detail (all 15 pages content in one call)
  Future<HoroscopeDetailResponse> getHoroscopeDetail(int lasoId) async {
    try {
      debugPrint('🚀 [HOROSCOPE DETAIL] Fetching full detail for laso_id: $lasoId');

      final dio = Dio();
      final requestData = {
        'laso_id': lasoId,
      };

      final response = await dio.post(
        '$_baseUrl/api/laso/detail',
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

      debugPrint('📡 [HOROSCOPE DETAIL] Response status: ${response.statusCode}');
      debugPrint('📡 [HOROSCOPE DETAIL] Response data size: ${response.data.toString().length} bytes');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = response.data as Map<String, dynamic>;
        debugPrint('🟢 [HOROSCOPE DETAIL] API SUCCESS');

        // Log response structure for debugging
        if (responseData.containsKey('data')) {
          final data = responseData['data'] as Map<String, dynamic>?;
          if (data != null) {
            debugPrint('📊 [HOROSCOPE DETAIL] Response contains: ${data.keys.toList()}');

            // Check if it has the expected fields
            final hasLasoData = data.containsKey('laso');
            final hasIsPremium = data.containsKey('ispremium');
            debugPrint('📊 [HOROSCOPE DETAIL] Has laso: $hasLasoData, Has isPremium: $hasIsPremium');
          }
        }

        return HoroscopeDetailResponse.fromJson(responseData);
      } else {
        debugPrint('❌ [HOROSCOPE DETAIL] API Error: ${response.statusCode} - ${response.data}');
        return HoroscopeDetailResponse(
          success: false,
          message: 'API Error: ${response.statusCode}',
        );
      }
    } catch (e) {
      debugPrint('❌ [HOROSCOPE DETAIL] Error: $e');
      return HoroscopeDetailResponse(
        success: false,
        message: 'Error: $e',
      );
    }
  }

  /// Generate field-specific content for horoscope palaces
  Future<GenerateFieldResponse> generateField({
    required int lasoId,
    required String fieldName,
    required Map<String, dynamic> apiData,
  }) async {
    return await _generateFieldWithRetry(lasoId, fieldName, apiData, retryCount: 2);
  }

  /// Generate field with retry logic for server errors
  Future<GenerateFieldResponse> _generateFieldWithRetry(
    int lasoId,
    String fieldName,
    Map<String, dynamic> apiData, {
    required int retryCount,
  }) async {
    try {
      debugPrint('🚀 [GENERATE-FIELD] Sending request - laso_id: $lasoId, field_name: $fieldName');

      // ✅ Validate request data size - format like TongQuanService
      final requestData = {
        'laso_id': lasoId,
        'field_name': fieldName,
        'api_data': apiData, // apiData already contains {'info': jsonEncoded(...)}
      };

      final requestJson = json.encode(requestData);
      final requestSize = requestJson.length;

      debugPrint('📊 [GENERATE-FIELD] Request size: $requestSize bytes');
      if (requestSize > 100000) { // 100KB limit
        debugPrint('⚠️ [GENERATE-FIELD] Large request detected: $requestSize bytes');
      }

      // Truncate large debug output
      if (requestSize < 5000) {
        debugPrint('📋 [GENERATE-FIELD] Full request: $requestJson');
      } else {
        debugPrint('📋 [GENERATE-FIELD] Request preview: ${requestJson.substring(0, 500)}...[TRUNCATED]');
      }

      final dio = Dio();

      // ✅ Configure Dio to handle redirects properly
      dio.options.followRedirects = true;
      dio.options.maxRedirects = 3;

      // ✅ Validate auth token before making request
      final authToken = _getAuthToken();
      debugPrint('🔐 [GENERATE-FIELD] Auth token: ${authToken.isEmpty ? 'MISSING' : 'Present'}');

      final response = await dio.post(
        '$_baseUrl/api/laso/generate-field',
        data: requestData,
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
            'Authorization': authToken,
          },
          sendTimeout: Duration(milliseconds: AppConfig.apiTimeout),
          receiveTimeout: Duration(milliseconds: AppConfig.apiTimeout),
          // ✅ Allow redirects in options as well
          followRedirects: true,
          maxRedirects: 3,
          validateStatus: (status) {
            // ✅ Accept success status codes, handle errors manually
            return status != null && status >= 200 && status < 600;
          },
        ),
      );

      debugPrint('📡 [GENERATE-FIELD] Response status: ${response.statusCode}');
      debugPrint('📡 [GENERATE-FIELD] Response headers: ${response.headers}');
      debugPrint('📡 [GENERATE-FIELD] Response data type: ${response.data.runtimeType}');

      // ✅ Handle different status codes properly
      if (response.statusCode == 200 || response.statusCode == 201) {
        // ✅ Check if response is valid JSON
        if (response.data is! Map<String, dynamic>) {
          debugPrint('❌ [GENERATE-FIELD] Response is not JSON: ${response.data}');
          return GenerateFieldResponse(
            success: false,
            message: 'Invalid response format - expected JSON but got ${response.data.runtimeType}',
          );
        }

        final responseData = response.data as Map<String, dynamic>;
        debugPrint('🟢 [GENERATE-FIELD] API SUCCESS - Response data: ${json.encode(responseData)}');
        return GenerateFieldResponse.fromJson(responseData);
      } else if (response.statusCode == 302) {
        // ✅ Handle redirect case specifically
        debugPrint('🔄 [GENERATE-FIELD] Received redirect (302)');
        debugPrint('📊 [GENERATE-FIELD] Response body: ${response.data}');
        return GenerateFieldResponse(
          success: false,
          message: 'Redirect error - This may indicate authentication issues. Please try logging in again.',
        );
      } else if (response.statusCode == 500) {
        // ✅ Handle 500 server errors with retry logic
        debugPrint('❌ [GENERATE-FIELD] Server error (500): ${response.data}');

        if (retryCount > 0) {
          debugPrint('🔄 [GENERATE-FIELD] Retrying in 2 seconds... ($retryCount retries left)');
          await Future.delayed(Duration(seconds: 2));
          return await _generateFieldWithRetry(lasoId, fieldName, apiData, retryCount: retryCount - 1);
        }

        // Extract server error message if available
        String errorMessage = 'Lỗi máy chủ. Vui lòng thử lại sau.';
        if (response.data is Map<String, dynamic>) {
          final serverResponse = response.data as Map<String, dynamic>;
          final serverMessage = serverResponse['message']?.toString() ?? '';

          if (serverMessage.isNotEmpty) {
            if (serverMessage.toLowerCase().contains('external api')) {
              errorMessage = 'Dịch vụ tạm thời không khả dụng. Vui lòng thử lại sau ít phút.';
            } else {
              errorMessage = 'Lỗi máy chủ: $serverMessage';
            }
          }
        }

        return GenerateFieldResponse(
          success: false,
          message: errorMessage,
        );
      } else {
        debugPrint('❌ [GENERATE-FIELD] API Error: ${response.statusCode} - ${response.data}');
        return GenerateFieldResponse(
          success: false,
          message: 'API Error: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      debugPrint('❌ [GENERATE-FIELD] DioException: ${e.message}');
      debugPrint('📊 [GENERATE-FIELD] Request: ${e.requestOptions.method} ${e.requestOptions.uri}');
      debugPrint('📊 [GENERATE-FIELD] Request data: ${e.requestOptions.data}');
      debugPrint('📊 [GENERATE-FIELD] Request headers: ${e.requestOptions.headers}');

      if (e.response != null) {
        debugPrint('📊 [GENERATE-FIELD] Response status: ${e.response!.statusCode}');
        debugPrint('📊 [GENERATE-FIELD] Response data: ${e.response!.data}');
        debugPrint('📊 [GENERATE-FIELD] Response headers: ${e.response!.headers}');

        // ✅ Handle 302 redirect error specifically
        if (e.response!.statusCode == 302) {
          return GenerateFieldResponse(
            success: false,
            message: 'Authentication required - Please log in again',
          );
        }

        // ✅ Handle other HTTP errors
        return GenerateFieldResponse(
          success: false,
          message: 'HTTP Error ${e.response!.statusCode}: ${e.response!.statusMessage}',
        );
      }

      // ✅ Handle network and other errors
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.sendTimeout) {
        return GenerateFieldResponse(
          success: false,
          message: 'Network timeout - Please check your connection',
        );
      }

      return GenerateFieldResponse(
        success: false,
        message: 'Network error: ${e.message}',
      );
    } catch (e) {
      debugPrint('❌ [GENERATE-FIELD] Unexpected error: $e');
      return GenerateFieldResponse(
        success: false,
        message: 'Unexpected error: $e',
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
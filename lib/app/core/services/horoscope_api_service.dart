import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../models/horoscope_api_models.dart';
import '../config/app_config.dart';

/// Service for handling horoscope API calls
class HoroscopeApiService {
  static String get _baseUrl => AppConfig.horoscopeImageApiUrl;
  static String get _authToken => AppConfig.horoscopeImageApiToken;

  /// Generate horoscope chart image
  Future<HoroscopeResponse> createHoroscope(HoroscopeInput input) async {
    try {
      debugPrint('🚀 Sending horoscope request: ${json.encode(input.toJson())}');

      final dio = Dio();
      final response = await dio.post(
        '$_baseUrl/store_laso.php',
        data: input.toJson(),
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Authorization': _authToken,
          },
          sendTimeout: Duration(milliseconds: AppConfig.apiTimeout),
          receiveTimeout: Duration(milliseconds: AppConfig.apiTimeout),
        ),
      );

      debugPrint('📡 Response status: ${response.statusCode}');
      debugPrint('📡 Response body: ${response.data}');

      if (response.statusCode == 200) {
        final responseData = response.data as Map<String, dynamic>;
        debugPrint('🟢 API SUCCESS - Response data: ${json.encode(responseData)}');

        if (responseData['data'] != null) {
          debugPrint('🔍 DEBUG - Inner data keys: ${responseData['data'].keys}');
          final imageUrl = responseData['data']['image_url'];
          debugPrint('🔍 DEBUG - Image URL in response: $imageUrl');

          // Validate if the provided image URL looks valid
          if (imageUrl != null && imageUrl is String) {
            if (imageUrl.isEmpty) {
              debugPrint('⚠️ WARNING - Image URL is empty');
            } else if (!imageUrl.startsWith('http')) {
              debugPrint('⚠️ WARNING - Image URL does not start with http: $imageUrl');
            } else {
              debugPrint('✅ Image URL looks valid: $imageUrl');
            }
          } else {
            debugPrint('❌ WARNING - Image URL is null or not a string: $imageUrl');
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
}
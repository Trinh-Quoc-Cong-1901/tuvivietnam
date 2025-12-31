import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../../../core/models/horoscope_api_models.dart';
import '../../../core/config/app_config.dart';
import '../../../core/services/storage_service.dart';

/// Service for fetching existing horoscope details
class HoroscopeDetailService {
  static String get _baseUrl => AppConfig.horoscopeImageApiUrl;

  /// Get auth token from storage
  static String _getAuthToken() {
    final token = StorageService.userToken;
    return token != null ? 'Bearer $token' : '';
  }

  /// Fetch existing horoscope detail by laso_id
  static Future<HoroscopeDetailResponse> fetchHoroscopeDetail(int lasoId) async {
    try {
      debugPrint('🔍 [DETAIL SERVICE] Fetching horoscope detail for laso_id: $lasoId');

      final dio = Dio();
      final requestData = {
        'laso_id': lasoId,
      };

      debugPrint('📋 [DETAIL SERVICE] Request payload: ${json.encode(requestData)}');
      debugPrint('🌐 [DETAIL SERVICE] URL: $_baseUrl/api/laso/detail');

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

      debugPrint('📡 [DETAIL SERVICE] Response status: ${response.statusCode}');
      debugPrint('📡 [DETAIL SERVICE] Response body: ${response.data}');

      // ✅ Debug the full response structure to find tổng quan content
      final responseData = response.data as Map<String, dynamic>;

      // Check top level data for content fields
      if (responseData['data'] != null) {
        final dataLevel = responseData['data'] as Map<String, dynamic>;
        debugPrint('🔍 [DETAIL SERVICE] Top level data keys: ${dataLevel.keys}');

        // Check for content in top level data
        for (final key in dataLevel.keys) {
          final value = dataLevel[key];
          if (value is String && value.length > 50 && (value.contains('Quan Lộc') || value.contains('Tài Bạch'))) {
            debugPrint('🎯 [DETAIL SERVICE] Found potential content in top level field "$key": ${value.substring(0, 100)}...');
          }
        }

        if (dataLevel['api_response'] != null) {
          final apiResponse = dataLevel['api_response'];
          debugPrint('🔍 [DETAIL SERVICE] api_response keys: ${apiResponse.keys}');
          if (apiResponse['data'] != null) {
            final apiResponseData = apiResponse['data'];
            debugPrint('🔍 [DETAIL SERVICE] api_response.data keys: ${apiResponseData.keys}');

            // Check luan_giai specifically
            if (apiResponseData['luan_giai'] != null) {
              debugPrint('🔍 [DETAIL SERVICE] luan_giai type: ${apiResponseData['luan_giai'].runtimeType}');
              debugPrint('🔍 [DETAIL SERVICE] luan_giai content: ${apiResponseData['luan_giai']}');
            }

            // Check all string fields that might contain content in api_response.data
            for (final key in apiResponseData.keys) {
              final value = apiResponseData[key];
              if (value is String && value.length > 50 && (value.contains('Quan Lộc') || value.contains('Tài Bạch'))) {
                debugPrint('🎯 [DETAIL SERVICE] Found potential content in api_response.data field "$key": ${value.substring(0, 100)}...');
              }
            }
          }

          // Also check top level api_response for content
          for (final key in apiResponse.keys) {
            final value = apiResponse[key];
            if (value is String && value.length > 50 && (value.contains('Quan Lộc') || value.contains('Tài Bạch'))) {
              debugPrint('🎯 [DETAIL SERVICE] Found potential content in api_response field "$key": ${value.substring(0, 100)}...');
            }
          }
        }
      }

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = response.data as Map<String, dynamic>;
        debugPrint('🟢 [DETAIL SERVICE] API SUCCESS - Response data keys: ${responseData.keys}');
        return HoroscopeDetailResponse.fromJson(responseData);
      } else {
        debugPrint('❌ [DETAIL SERVICE] API Error: ${response.statusCode} - ${response.data}');
        return HoroscopeDetailResponse(
          success: false,
          message: 'API Error: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      debugPrint('❌ [DETAIL SERVICE] DioException: ${e.message}');
      debugPrint('📊 [DETAIL SERVICE] Request: ${e.requestOptions.method} ${e.requestOptions.uri}');
      debugPrint('📊 [DETAIL SERVICE] Request data: ${e.requestOptions.data}');
      debugPrint('📊 [DETAIL SERVICE] Request headers: ${e.requestOptions.headers}');

      if (e.response != null) {
        debugPrint('📊 [DETAIL SERVICE] Response status: ${e.response!.statusCode}');
        debugPrint('📊 [DETAIL SERVICE] Response data: ${e.response!.data}');

        // Try to extract error message from response
        final responseData = e.response!.data;
        String errorMessage = 'API Error: ${e.response!.statusCode}';

        if (responseData is Map<String, dynamic>) {
          final serverMessage = responseData['message'] ?? responseData['error'] ?? responseData['detail'];
          if (serverMessage != null) {
            errorMessage += ' - $serverMessage';
          }
        } else if (responseData is String) {
          errorMessage += ' - $responseData';
        }

        return HoroscopeDetailResponse(
          success: false,
          message: errorMessage,
        );
      }

      return HoroscopeDetailResponse(
        success: false,
        message: 'Network Error: ${e.message}',
      );
    } catch (e) {
      debugPrint('❌ [DETAIL SERVICE] Unexpected error: $e');
      return HoroscopeDetailResponse(
        success: false,
        message: 'Unexpected Error: $e',
      );
    }
  }
}

/// Model for horoscope detail API response
class HoroscopeDetailResponse {
  final bool success;
  final String? message;
  final HoroscopeDetailData? data;

  HoroscopeDetailResponse({
    required this.success,
    this.message,
    this.data,
  });

  factory HoroscopeDetailResponse.fromJson(Map<String, dynamic> json) {
    return HoroscopeDetailResponse(
      success: json['success'] ?? false,
      message: json['message'],
      data: json['data'] != null ? HoroscopeDetailData.fromJson(json['data']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      if (message != null) 'message': message,
      if (data != null) 'data': data!.toJson(),
    };
  }
}

/// Model for horoscope detail data
class HoroscopeDetailData {
  final String? imageUrl;
  final String? tongQuanContent;
  final Map<String, dynamic>? horoscopeDetails;
  final Map<String, dynamic>? inputSummary;
  final int? lasoId;

  HoroscopeDetailData({
    this.imageUrl,
    this.tongQuanContent,
    this.horoscopeDetails,
    this.inputSummary,
    this.lasoId,
  });

  factory HoroscopeDetailData.fromJson(Map<String, dynamic> json) {
    debugPrint('🔍 [DETAIL DATA] Parsing response with keys: ${json.keys}');

    // Try multiple possible field names for tong quan content at top level
    String? tongQuan = json['tong_quan_content'] ??
                     json['tongquan_content'] ??
                     json['content'] ??
                     json['generated_content'] ??
                     json['overview_content'];

    // ✅ Search for content in all top level string fields that might contain overview
    for (final key in json.keys) {
      if (tongQuan != null) break;
      final value = json[key];
      if (value is String && value.length > 100 && (value.contains('Quan Lộc') || value.contains('Tài Bạch'))) {
        tongQuan = value;
        debugPrint('🎯 [DETAIL DATA] Found content in top level field "$key"');
        break;
      }
    }

    // Handle nested structure for laso data
    Map<String, dynamic>? lasoDetails;
    Map<String, dynamic>? inputSummary;
    String? imageUrl = json['image_url'];
    int? lasoId = json['laso_id'] ?? json['id'];

    // ✅ NEW: Check if data is nested in 'api_response' field (MAIN FIX)
    if (json['api_response'] != null && json['api_response'] is Map<String, dynamic>) {
      final apiResponse = json['api_response'] as Map<String, dynamic>;
      debugPrint('🔍 [DETAIL DATA] Found api_response with keys: ${apiResponse.keys}');

      if (apiResponse['data'] != null && apiResponse['data'] is Map<String, dynamic>) {
        final apiResponseData = apiResponse['data'] as Map<String, dynamic>;
        debugPrint('🔍 [DETAIL DATA] Found api_response.data with keys: ${apiResponseData.keys}');

        lasoDetails = apiResponseData['laso_details'] ?? apiResponseData['horoscope_details'];
        inputSummary = apiResponseData['input_summary'];
        imageUrl = imageUrl ?? apiResponseData['image_url'];

        // ✅ Look for tổng quan content in api_response structure
        tongQuan = tongQuan ??
                   apiResponseData['tong_quan_content'] ??
                   apiResponseData['tongquan_content'] ??
                   apiResponseData['content'] ??
                   apiResponseData['generated_content'];

        // ✅ Check in luan_giai field as well
        if (tongQuan == null && apiResponseData['luan_giai'] is Map<String, dynamic>) {
          final luanGiai = apiResponseData['luan_giai'] as Map<String, dynamic>;
          tongQuan = luanGiai['content'] ??
                     luanGiai['tong_quan'] ??
                     luanGiai['tong_quan_content'] ??
                     luanGiai['generated_content'];
          debugPrint('🔍 [DETAIL DATA] Checking luan_giai keys: ${luanGiai.keys}');
        }

        // ✅ Search all string fields in api_response.data for content
        if (tongQuan == null) {
          for (final key in apiResponseData.keys) {
            final value = apiResponseData[key];
            if (value is String && value.length > 100 && (value.contains('Quan Lộc') || value.contains('Tài Bạch'))) {
              tongQuan = value;
              debugPrint('🎯 [DETAIL DATA] Found content in api_response.data field "$key"');
              break;
            }
          }
        }

        debugPrint('🔍 [DETAIL DATA] Extracted tongQuan from api_response: ${tongQuan?.substring(0, tongQuan!.length > 100 ? 100 : tongQuan!.length) ?? 'null'}...');
      }

      // Also check for tong_quan in direct api_response level
      tongQuan = tongQuan ??
                 apiResponse['tong_quan_content'] ??
                 apiResponse['tongquan_content'];

      // ✅ Search all string fields in api_response for content
      if (tongQuan == null) {
        for (final key in apiResponse.keys) {
          final value = apiResponse[key];
          if (value is String && value.length > 100 && (value.contains('Quan Lộc') || value.contains('Tài Bạch'))) {
            tongQuan = value;
            debugPrint('🎯 [DETAIL DATA] Found content in api_response field "$key"');
            break;
          }
        }
      }
    }

    // Check if data is nested in 'laso' field (EXISTING LOGIC)
    if (json['laso'] != null && json['laso'] is Map<String, dynamic>) {
      final lasoData = json['laso'] as Map<String, dynamic>;
      lasoId = lasoId ?? lasoData['laso_id'];

      // Check for api_response nested structure
      if (lasoData['api_response'] != null && lasoData['api_response']['data'] != null) {
        final apiResponseData = lasoData['api_response']['data'];
        lasoDetails = lasoDetails ?? (apiResponseData['laso_details'] ?? apiResponseData['horoscope_details']);
        inputSummary = inputSummary ?? apiResponseData['input_summary'];
        imageUrl = imageUrl ?? apiResponseData['image_url'];
      }

      // Also check for direct tong_quan content in laso
      tongQuan = tongQuan ?? lasoData['tong_quan_content'] ?? lasoData['tongquan_content'];
    }

    // Fallback to direct structure
    lasoDetails = lasoDetails ?? json['laso_details'] ?? json['horoscope_details'];
    inputSummary = inputSummary ?? json['input_summary'];

    debugPrint('🔍 [DETAIL DATA] Final tongQuan length: ${tongQuan?.length ?? 0}');
    debugPrint('🔍 [DETAIL DATA] Final lasoDetails keys: ${lasoDetails?.keys ?? []}');

    return HoroscopeDetailData(
      imageUrl: imageUrl,
      tongQuanContent: tongQuan,
      horoscopeDetails: lasoDetails,
      inputSummary: inputSummary,
      lasoId: lasoId,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (imageUrl != null) 'image_url': imageUrl,
      if (tongQuanContent != null) 'tong_quan_content': tongQuanContent,
      if (horoscopeDetails != null) 'horoscope_details': horoscopeDetails,
      if (inputSummary != null) 'input_summary': inputSummary,
      if (lasoId != null) 'laso_id': lasoId,
    };
  }
}
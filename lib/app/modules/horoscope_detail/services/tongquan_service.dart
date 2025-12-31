import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../../../core/models/horoscope_api_models.dart';
import '../../../core/config/app_config.dart';
import '../../../core/services/storage_service.dart';

/// Service for generating overview (tổng quan) content for horoscopes
class TongQuanService {
  static String get _baseUrl => AppConfig.horoscopeImageApiUrl;

  /// Get auth token from storage
  static String _getAuthToken() {
    final token = StorageService.userToken;
    return token != null ? 'Bearer $token' : '';
  }

  /// Generate tổng quan content after horoscope creation
  static Future<TongQuanResponse> generateTongQuan(
    HoroscopeResponse horoscopeResponse,
  ) async {
    try {
      debugPrint('🔮 [TỔNG QUAN SERVICE] Starting to generate overview content...');

      // Extract laso_id from response
      final lasoId = _extractLasoIdFromResponse(horoscopeResponse);
      if (lasoId == null) {
        debugPrint('⚠️ [TỔNG QUAN SERVICE] Could not extract laso_id from response');
        return TongQuanResponse(
          success: false,
          message: 'Không thể trích xuất laso_id từ response',
        );
      }

      // Prepare api_data EXACTLY like app lich-am buildOverviewPayload
      final lasoData = {
        'data': {
          'laso_details': horoscopeResponse.data?.horoscopeDetails ?? {},
          'input_summary': horoscopeResponse.data?.inputSummary ?? {},
        }
      };

      final apiData = _buildOverviewPayload(lasoData);
      if (apiData.isEmpty) {
        debugPrint('⚠️ [TỔNG QUAN SERVICE] Could not build overview payload');
        return TongQuanResponse(
          success: false,
          message: 'Không thể tạo payload cho API tổng quan',
        );
      }

      debugPrint('🚀 [TỔNG QUAN SERVICE] Calling API with laso_id: $lasoId');
      debugPrint('📊 [TỔNG QUAN SERVICE] Payload type: ${apiData['type']}');
      debugPrint('📊 [TỔNG QUAN SERVICE] Cung count: ${(apiData['cung_tongquan'] as List?)?.length ?? 0}');

      // Call tổng quan API
      final tongQuanResponse = await _callTongQuanAPI(lasoId, apiData);
      return tongQuanResponse;
    } catch (e) {
      debugPrint('❌ [TỔNG QUAN SERVICE] Error generating overview: $e');
      return TongQuanResponse(
        success: false,
        message: 'Lỗi khi tạo nội dung tổng quan: $e',
      );
    }
  }

  /// Call the tổng quan API endpoint with fallback strategy
  static Future<TongQuanResponse> _callTongQuanAPI(
    int lasoId,
    Map<String, dynamic> apiData,
  ) async {
    // Define fallback endpoints to handle server configuration issues
    final endpoints = [
      '/api/laso/generate-tongquan', // Original endpoint
      '/generate',                   // Lich-am style endpoint
      '/api/generate',              // Alternative endpoint
    ];

    debugPrint('🚀 [API CALL] Sending tổng quan request with fallback strategy');
    debugPrint('🔑 [API CALL] laso_id: $lasoId');
    debugPrint('📦 [API CALL] api_data type: ${apiData['type']}');
    debugPrint('📦 [API CALL] api_data cung_tongquan count: ${(apiData['cung_tongquan'] as List?)?.length ?? 0}');
    debugPrint('📦 [API CALL] api_data info_ten: ${apiData['info_ten']}');

    // Try each endpoint with different payload structures
    for (int i = 0; i < endpoints.length; i++) {
      final endpoint = endpoints[i];
      final url = '$_baseUrl$endpoint';
      debugPrint('🌐 [API CALL] Trying endpoint ${i + 1}/${endpoints.length}: $url');

      try {
        final dio = Dio();

        // Different payload structures for different endpoints
        Map<String, dynamic> requestData;

        if (endpoint == '/api/laso/generate-tongquan') {
          // Original structure - wrap api_data in "info" field and stringify
          requestData = {
            'laso_id': lasoId,
            'api_data': {
              'info': json.encode(apiData), // Stringify the payload and wrap in "info" field like lich-am
            },
          };
        } else if (endpoint == '/generate') {
          // Lich-am style structure
          requestData = {
            'laso_id': lasoId,
            'api_data': apiData, // Direct structure like lich-am
          };
        } else {
          // Alternative structure for /api/generate
          requestData = {
            'laso_id': lasoId,
            'info': json.encode(apiData), // Direct stringified info
          };
        }

        // Log payload for current endpoint
        debugPrint('📋 [API CALL] Payload for $endpoint: ${json.encode(requestData)}');

        final response = await dio.post(
          url,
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

        debugPrint('📡 [API CALL] Response status: ${response.statusCode} for $endpoint');
        debugPrint('📡 [API CALL] Response body: ${response.data}');

        if (response.statusCode == 200 || response.statusCode == 201) {
          final responseData = response.data as Map<String, dynamic>;
          debugPrint('🟢 [API CALL] API SUCCESS with endpoint: $endpoint');
          debugPrint('🟢 [API CALL] Response data: ${json.encode(responseData)}');
          return TongQuanResponse.fromJson(responseData);
        } else {
          debugPrint('❌ [API CALL] Non-200 status ${response.statusCode} for $endpoint, trying next...');
          continue;
        }
      } on DioException catch (e) {
        debugPrint('❌ [API CALL] DioException for $endpoint: ${e.message}');
        debugPrint('📊 [API CALL] Request: ${e.requestOptions.method} ${e.requestOptions.uri}');

        if (e.response != null) {
          debugPrint('📊 [API CALL] Response status: ${e.response!.statusCode}');
          debugPrint('📊 [API CALL] Response data: ${e.response!.data}');

          // If this is the last endpoint, return the error
          if (i == endpoints.length - 1) {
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

            return TongQuanResponse(
              success: false,
              message: errorMessage,
            );
          }
        }

        // Continue to next endpoint if not the last one
        debugPrint('🔄 [API CALL] Trying next endpoint after error...');
        continue;
      } catch (e) {
        debugPrint('❌ [API CALL] Unexpected error for $endpoint: $e');

        // If this is the last endpoint, return the error
        if (i == endpoints.length - 1) {
          return TongQuanResponse(
            success: false,
            message: 'Unexpected Error: $e',
          );
        }

        // Continue to next endpoint
        debugPrint('🔄 [API CALL] Trying next endpoint after unexpected error...');
        continue;
      }
    }

    // If all endpoints fail
    debugPrint('❌ [API CALL] All endpoints failed');
    return TongQuanResponse(
      success: false,
      message: 'Tất cả endpoints đều thất bại. Vui lòng kiểm tra kết nối mạng.',
    );
  }

  /// Extract laso_id from create horoscope response
  static int? _extractLasoIdFromResponse(HoroscopeResponse response) {
    try {
      debugPrint('🔍 [EXTRACT LASO ID] Starting extraction...');

      // Strategy 1: Direct access from HoroscopeResponse.lasoId (now available)
      if (response.lasoId != null) {
        debugPrint('✅ [EXTRACT LASO ID] Found direct lasoId in response: ${response.lasoId}');
        return response.lasoId;
      }

      // Strategy 2: Check response JSON for fallback
      final responseJson = response.toJson();
      debugPrint('📊 [RESPONSE] Response keys: ${responseJson.keys}');

      if (responseJson.containsKey('laso_id')) {
        final lasoId = responseJson['laso_id'];
        debugPrint('✅ [EXTRACT LASO ID] Found laso_id in response JSON: $lasoId');
        return lasoId is int ? lasoId : int.tryParse(lasoId.toString());
      }

      // Strategy 3: Check data structure (fallback)
      final data = response.data;
      if (data != null) {
        final dataJson = data.toJson();
        debugPrint('📊 [DATA] Data keys: ${dataJson.keys}');

        if (dataJson.containsKey('laso_id')) {
          final lasoId = dataJson['laso_id'];
          debugPrint('✅ [EXTRACT LASO ID] Found laso_id in data: $lasoId');
          return lasoId is int ? lasoId : int.tryParse(lasoId.toString());
        }

        // Strategy 4: Check nested structures as last resort
        final horoscopeDetails = data.horoscopeDetails;
        if (horoscopeDetails != null && horoscopeDetails.containsKey('laso_id')) {
          final lasoId = horoscopeDetails['laso_id'];
          debugPrint('✅ [EXTRACT LASO ID] Found laso_id in horoscope details: $lasoId');
          return lasoId is int ? lasoId : int.tryParse(lasoId.toString());
        }

        final inputSummary = data.inputSummary;
        if (inputSummary != null && inputSummary.containsKey('laso_id')) {
          final lasoId = inputSummary['laso_id'];
          debugPrint('✅ [EXTRACT LASO ID] Found laso_id in input summary: $lasoId');
          return lasoId is int ? lasoId : int.tryParse(lasoId.toString());
        }
      }

      debugPrint('⚠️ [EXTRACT LASO ID] Could not find laso_id in any location');
      debugPrint('📄 [DEBUG] Response JSON: ${responseJson.toString()}');
      return null;
    } catch (e) {
      debugPrint('❌ [EXTRACT LASO ID] Error extracting laso_id: $e');
      return null;
    }
  }

  /// Build overview payload exactly like app lich-am
  static Map<String, dynamic> _buildOverviewPayload(Map<String, dynamic> lasoData) {
    try {
      debugPrint('🔨 [BUILD PAYLOAD] Starting to build overview payload...');
      debugPrint('📊 [BUILD PAYLOAD] Input lasoData keys: ${lasoData.keys}');

      if (lasoData['data'] != null) {
        final data = lasoData['data'];
        debugPrint('📊 [BUILD PAYLOAD] Data keys: ${data.keys}');

        if (data['laso_details'] != null) {
          final lasoDetails = data['laso_details'];
          debugPrint('📊 [BUILD PAYLOAD] Laso details keys: ${lasoDetails.keys}');

          if (lasoDetails['palaces'] != null) {
            final palaces = lasoDetails['palaces'];
            debugPrint('📊 [BUILD PAYLOAD] Available palaces: ${palaces.keys}');

            // Log a sample palace structure
            final firstPalace = palaces.values.first;
            if (firstPalace is Map<String, dynamic>) {
              debugPrint('📊 [BUILD PAYLOAD] Sample palace keys: ${firstPalace.keys}');
              debugPrint('📊 [BUILD PAYLOAD] Sample cung_chuc_nang: ${firstPalace['cung_chuc_nang']}');
            }
          }
        }
      }

      // Get 7 palaces for tổng quan: Mệnh, Quan Lộc, Tài Bạch, Phúc Đức, Phu Thê, Tử Tức, Tật Ách
      debugPrint('🔍 [BUILD PAYLOAD] Searching for required palaces...');
      final menh = _getPalaceByFunction(lasoData, 'MỆNH');
      final quanLoc = _getPalaceByFunction(lasoData, 'QUAN LỘC');
      final taiBach = _getPalaceByFunction(lasoData, 'TÀI BẠCH');
      final phucDuc = _getPalaceByFunction(lasoData, 'PHÚC ĐỨC');
      final phuThe = _getPalaceByFunction(lasoData, 'PHU THÊ');
      final tuTuc = _getPalaceByFunction(lasoData, 'TỬ TỨC');
      final tatAch = _getPalaceByFunction(lasoData, 'TẬT ÁCH');

      debugPrint('🔍 [BUILD PAYLOAD] Found palaces - MỆNH: ${menh != null}, QUAN LỘC: ${quanLoc != null}, TÀI BẠCH: ${taiBach != null}, PHÚC ĐỨC: ${phucDuc != null}, PHU THÊ: ${phuThe != null}, TỬ TỨC: ${tuTuc != null}, TẬT ÁCH: ${tatAch != null}');

      // Get info_ten (only gioi_tinh like lich-am)
      final infoTen = _extractInfoTenForApi(lasoData);
      debugPrint('📊 [BUILD PAYLOAD] info_ten extracted: $infoTen');

      // Filter null values and normalize palaces
      final validPalaces = [menh, quanLoc, taiBach, phucDuc, phuThe, tuTuc, tatAch]
          .where((palace) => palace != null)
          .cast<Map<String, dynamic>>()
          .toList();

      debugPrint('🔍 [BUILD PAYLOAD] Valid palaces count: ${validPalaces.length}');

      final cungTongQuan = validPalaces
          .map((palace) => _normalizePalaceForOverview(palace))
          .where((palace) => palace != null)
          .cast<Map<String, dynamic>>()
          .toList();

      debugPrint('🔍 [BUILD PAYLOAD] Normalized palaces count: ${cungTongQuan.length}');

      // Log first normalized palace for debugging
      if (cungTongQuan.isNotEmpty) {
        debugPrint('📊 [BUILD PAYLOAD] Sample normalized palace: ${json.encode(cungTongQuan.first)}');
      }

      final payload = {
        'type': 'tong_quan',
        'info_ten': infoTen,
        'cung_tongquan': cungTongQuan,
      };

      debugPrint('✅ [BUILD PAYLOAD] Built payload with ${cungTongQuan.length} palaces');
      debugPrint('📊 [BUILD PAYLOAD] Final payload size: ${json.encode(payload).length} characters');

      return payload;
    } catch (e) {
      debugPrint('❌ [BUILD PAYLOAD] Error building overview payload: $e');
      debugPrint('❌ [BUILD PAYLOAD] Stack trace: ${StackTrace.current}');
      return {};
    }
  }

  /// Get palace by function name (like lich-am extractInfoCung)
  static Map<String, dynamic>? _getPalaceByFunction(Map<String, dynamic> lasoData, String funcName) {
    try {
      final data = lasoData['data'];
      if (data == null) return null;

      final lasoDetails = data['laso_details'];
      if (lasoDetails == null) return null;

      final palaces = lasoDetails['palaces'];
      if (palaces == null || palaces is! Map<String, dynamic>) return null;

      // Search for palace by cung_chuc_nang matching funcName
      for (String key in palaces.keys) {
        final palaceInfo = palaces[key];
        if (palaceInfo is! Map<String, dynamic>) continue;

        final cungChucNang = palaceInfo['cung_chuc_nang']?.toString() ?? '';

        // Check if cung_chuc_nang matches funcName (with or without "(THÂN)")
        if (cungChucNang == funcName ||
            cungChucNang == '$funcName (THÂN)' ||
            cungChucNang.replaceAll('(THÂN)', '').trim() == funcName) {
          debugPrint('✅ [GET PALACE] Found $funcName: $key');
          return palaceInfo;
        }
      }

      debugPrint('⚠️ [GET PALACE] Palace $funcName not found');
      return null;
    } catch (e) {
      debugPrint('❌ [GET PALACE] Error finding palace $funcName: $e');
      return null;
    }
  }

  /// Extract info_ten for API (only gioi_tinh like lich-am)
  static Map<String, dynamic> _extractInfoTenForApi(Map<String, dynamic> lasoData) {
    try {
      final data = lasoData['data'];
      if (data == null) {
        throw Exception('No data field in lasoData');
      }

      final inputSummary = data['input_summary'];
      if (inputSummary == null) {
        throw Exception('No input_summary field in data');
      }

      // Get gioi_tinh from laso_details.info or fallback to input_summary
      final lasoDetails = data['laso_details'];
      final fullInfo = lasoDetails?['info'];
      String gioiTinh = 'Nam';

      if (fullInfo != null && fullInfo is Map<String, dynamic>) {
        gioiTinh = fullInfo['gioi_tinh']?.toString() ??
                   inputSummary['gioi_tinh']?.toString() ??
                   'Nam';
      } else {
        gioiTinh = inputSummary['gioi_tinh']?.toString() ?? 'Nam';
      }

      debugPrint('✅ [INFO TEN] Extracted gioi_tinh: $gioiTinh');
      return {'gioi_tinh': gioiTinh};
    } catch (e) {
      debugPrint('❌ [INFO TEN] Error extracting: $e, using fallback');
      return {'gioi_tinh': 'Nam'};
    }
  }

  /// Normalize palace data for overview (like lich-am norm function)
  static Map<String, dynamic>? _normalizePalaceForOverview(Map<String, dynamic> palace) {
    try {
      final m = <String, dynamic>{};

      // Required fields to keep (exclude ten_cung/can_chi_cung for Tổng quan)
      m['cung_chuc_nang'] = palace['cung_chuc_nang'];
      m['dai_van'] = palace['dai_van'];

      // Process special data - simplify to only include names
      final specialArray = palace['special'];
      if (specialArray is List && specialArray.isNotEmpty) {
        m['special'] = specialArray.map((item) {
          if (item is Map<String, dynamic> && item.containsKey('name')) {
            return {'name': item['name']};
          }
          return item;
        }).toList();
      } else {
        m['special'] = [];
      }

      // Apply star data processing - simplify to names only
      m['chinh_tinh'] = _extractStarNames(palace['chinh_tinh']);
      m['phu_tinh_cat'] = _extractStarNames(palace['phu_tinh_cat']);
      m['phu_tinh_sat'] = _extractStarNames(palace['phu_tinh_sat']);

      // Only return if it has meaningful data
      if (m['cung_chuc_nang']?.toString().isNotEmpty == true) {
        return m;
      }

      return null;
    } catch (e) {
      debugPrint('❌ [NORMALIZE] Error normalizing palace: $e');
      return null;
    }
  }

  /// Extract star names from star array (like lich-am)
  static List<String> _extractStarNames(dynamic starArray) {
    try {
      if (starArray is List) {
        return starArray
            .map((star) {
              if (star is Map<String, dynamic>) {
                return star['name']?.toString() ?? '';
              } else if (star is String) {
                return star;
              }
              return '';
            })
            .where((name) => name.isNotEmpty)
            .cast<String>()
            .toList();
      }
      return [];
    } catch (e) {
      debugPrint('❌ [EXTRACT STARS] Error: $e');
      return [];
    }
  }
}
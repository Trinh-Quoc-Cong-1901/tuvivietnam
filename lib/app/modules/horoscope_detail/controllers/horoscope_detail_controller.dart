import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:share_plus/share_plus.dart';
import 'package:flutter/services.dart';
import '../../../core/services/horoscope_api_service.dart';
import '../../../core/models/horoscope_api_models.dart';
import '../../../core/utils/horoscope_image_path_resolver.dart';
import '../../../core/services/horoscope_storage_service.dart';
import '../../../core/controllers/premium_controller.dart';
import '../../../core/services/horoscope_premium_service.dart';
import '../../../core/services/image_download_service.dart';
import '../../../core/widgets/premium_usage_dialog.dart';
import '../../horoscope/controllers/horoscope_controller.dart';
import '../services/horoscope_creation_service.dart';
import '../services/horoscope_detail_service.dart';
import '../services/tongquan_service.dart';
import 'dart:async';

class HoroscopeDetailController extends GetxController {
  // Observable properties
  final RxString name = ''.obs;
  final RxString gender = ''.obs;
  final RxString birthPlace = ''.obs;
  final RxString cungMenh = ''.obs;
  final RxString cungThan = ''.obs;
  final RxBool isDownloading = false.obs;
  final RxBool isGeneratingImage = false.obs;
  final RxBool isLoadingNewImage = false.obs;
  final RxBool isSharing = false.obs;
  final RxString source = ''.obs; // Track navigation source

  // Download protection
  DateTime? _lastDownloadTime;
  final RxInt cooldownSeconds = 0.obs;

  // Horoscope image data
  final RxString imageUrl = ''.obs;
  final RxString localImagePath = ''.obs;
  final RxBool hasImage = false.obs;
  final RxString imageError = ''.obs;

  // Cache and error management
  final RxBool cacheAvailable = true.obs;
  final RxInt retryCount = 0.obs;
  final RxBool isInitialized = false.obs;
  Timer? _initializationTimeout;

  // Original form data
  final Rx<Map<String, dynamic>> horoscopeData = Rx<Map<String, dynamic>>({});

  // Birth data for API
  final Rx<DateTime?> birthDate = Rx<DateTime?>(null);
  final RxString birthHour = ''.obs;
  final RxInt viewYear = DateTime.now().year.obs;

  // Tổng quan state management
  final RxBool isLoadingTongQuan = false.obs;
  final RxString tongQuanContent = ''.obs;
  final RxString tongQuanError = ''.obs;
  final RxBool tongQuanGenerated = false.obs;

  // Existing horoscope tracking
  final RxnInt lasoId = RxnInt(); // For existing horoscope detail API

  @override
  void onInit() {
    super.onInit();

    _initializeControllerSimple();
  }

  /// Simple init: parse args and call API once (no retries/complex guards)
  Future<void> _initializeControllerSimple() async {
    try {
      final args = Get.arguments;
      debugPrint('🔍 HoroscopeDetailController received args: $args');
      bool hasApiResponse = false;

      if (args != null && args is Map<String, dynamic>) {
        // Check if we have apiResponse BEFORE parsing arguments
        hasApiResponse = args['apiResponse'] != null && args['apiResponse'] is HoroscopeResponse;
        _parseArguments(args);
      }

      // ✅ FIXED: Don't fetch existing horoscope if we just created a new one with apiResponse
      if (lasoId.value != null && !hasApiResponse) {
        // Existing horoscope with laso_id - fetch details from API
        debugPrint('📋 [INIT] Fetching existing horoscope detail for laso_id: ${lasoId.value}');
        await _fetchExistingHoroscopeDetail();
      } else if (hasApiResponse) {
        // Fresh horoscope with apiResponse - use background generation
        debugPrint('✅ [INIT] Skipping existing fetch - using fresh apiResponse data');
      } else if (_isExistingHoroscope()) {
        // Existing horoscope but missing laso_id - try to generate from local data
        debugPrint('⚠️ [INIT] Existing horoscope without laso_id - will try to generate tổng quan from local data');
        _generateTongQuanFromLocalData();
      } else if (imageUrl.value.isEmpty && localImagePath.value.isEmpty) {
        // Completely new horoscope - generate from scratch
        debugPrint('🚀 [INIT] Generating new horoscope image');
        await _generateSimpleHoroscopeImage();
      }
    } catch (e) {
      debugPrint('❌ [INIT SIMPLE] Failed to initialize: $e');
      imageError.value = 'Không thể tải lá số. Vui lòng thử lại.';
    } finally {
      isInitialized.value = true;
    }
  }

  /// Parse arguments with null safety
  void _parseArguments(Map<String, dynamic> args) {
    try {
      source.value = args['source']?.toString() ?? '';
      name.value = args['name']?.toString() ?? '';
      gender.value = args['gender']?.toString() ?? '';
      birthPlace.value = args['birthPlace']?.toString() ?? '';
      cungMenh.value = args['cungMenh']?.toString() ?? '';
      cungThan.value = args['cungThan']?.toString() ?? '';
      imageUrl.value = args['imageUrl']?.toString() ?? '';
      localImagePath.value = args['localImagePath']?.toString() ?? '';

      // Handle horoscope data with type safety
      final horoscopeDataArg = args['horoscopeData'];
      if (horoscopeDataArg is Map<String, dynamic>) {
        horoscopeData.value = horoscopeDataArg;
      } else {
        horoscopeData.value = {};
      }

      if (imageUrl.value.isEmpty && horoscopeData.value.isNotEmpty) {
        final rawImageUrl = horoscopeData.value['image_url'] ??
            horoscopeData.value['imageUrl'];
        if (rawImageUrl is String && rawImageUrl.isNotEmpty) {
          imageUrl.value = rawImageUrl;
        }
      }

      // Extract birth data for API
      _parseBirthDate(args['birthDate']);
      birthHour.value = args['birthHour']?.toString() ?? '';
      _parseViewYear(args['viewYear']);

      // Extract laso_id for existing horoscope
      _parseLasoId(args['lasoId']);

      // Check if we have apiResponse from create flow - generate tongquan in background
      final apiResponseArg = args['apiResponse'];
      if (apiResponseArg != null && apiResponseArg is HoroscopeResponse) {
        debugPrint('✅ [PARSE ARGS] Found apiResponse - will generate tongquan in background');

        // Set loading state immediately so UI shows loading from start
        isLoadingTongQuan.value = true;
        tongQuanError.value = '';
        tongQuanGenerated.value = false;

        // Extract laso_id from apiResponse
        _extractLasoIdFromApiResponse(apiResponseArg);
        // Generate tongquan in background without blocking UI
        _generateTongQuanInBackground(apiResponseArg);
      }

      // Update hasImage state if we have any image source
      if (imageUrl.value.isNotEmpty || localImagePath.value.isNotEmpty) {
        hasImage.value = true;
      }

      // ✅ RETRY: If laso_id is still null after parsing all data, try fallback again
      if (lasoId.value == null && horoscopeData.value.isNotEmpty) {
        final fallbackId = _extractLasoIdFromHoroscopeDataFallback();
        if (fallbackId != null) {
          lasoId.value = fallbackId;
          debugPrint('🔗 [RETRY] Successfully extracted laso_id after parsing: ${lasoId.value}');
        }
      }

    } catch (e) {
      debugPrint('⚠️ [PARSE ARGS] Error parsing arguments: $e');
      // Set default values on error
      viewYear.value = DateTime.now().year;
    }
  }

  /// Parse birth date with error handling
  void _parseBirthDate(dynamic birthDateArg) {
    try {
      if (birthDateArg is DateTime) {
        birthDate.value = birthDateArg;
      } else if (birthDateArg is String && birthDateArg.isNotEmpty) {
        birthDate.value = DateTime.parse(birthDateArg);
      } else {
        birthDate.value = null;
      }
    } catch (e) {
      debugPrint('Warning: Could not parse birthDate: $birthDateArg, error: $e');
      birthDate.value = null;
    }
  }

  /// Parse view year with error handling
  void _parseViewYear(dynamic viewYearArg) {
    try {
      if (viewYearArg is int) {
        viewYear.value = viewYearArg;
      } else if (viewYearArg is String && viewYearArg.isNotEmpty) {
        viewYear.value = int.tryParse(viewYearArg) ?? DateTime.now().year;
      } else {
        viewYear.value = DateTime.now().year;
      }
    } catch (e) {
      debugPrint('Warning: Could not parse viewYear: $viewYearArg, error: $e');
      viewYear.value = DateTime.now().year;
    }
  }

  /// Parse laso_id for existing horoscope with fallback
  void _parseLasoId(dynamic lasoIdArg) {
    try {
      if (lasoIdArg is int) {
        lasoId.value = lasoIdArg;
      } else if (lasoIdArg is String && lasoIdArg.isNotEmpty) {
        lasoId.value = int.tryParse(lasoIdArg);
      } else {
        lasoId.value = null;
      }

      // ✅ FALLBACK: If laso_id is still null, try to extract from horoscope data
      if (lasoId.value == null && horoscopeData.value.isNotEmpty) {
        lasoId.value = _extractLasoIdFromHoroscopeDataFallback();
      }

      debugPrint('🔍 [PARSE LASO ID] Extracted laso_id: ${lasoId.value}');
    } catch (e) {
      debugPrint('Warning: Could not parse lasoId: $lasoIdArg, error: $e');
      lasoId.value = null;
    }
  }

  /// Fallback method to extract laso_id from horoscope data
  int? _extractLasoIdFromHoroscopeDataFallback() {
    try {
      // Strategy 1: Check direct laso_id field
      if (horoscopeData.value['laso_id'] is int) {
        final id = horoscopeData.value['laso_id'] as int;
        debugPrint('🔗 [FALLBACK] Found laso_id in horoscope data: $id');
        return id;
      }

      // Strategy 2: Check api_response.laso_id
      final apiResponse = horoscopeData.value['api_response'];
      if (apiResponse is Map<String, dynamic> && apiResponse['laso_id'] is int) {
        final id = apiResponse['laso_id'] as int;
        debugPrint('🔗 [FALLBACK] Found laso_id in api_response: $id');
        return id;
      }

      // Strategy 3: Check nested data structures
      final data = horoscopeData.value['horoscope_details'];
      if (data is Map<String, dynamic> && data['laso_id'] is int) {
        final id = data['laso_id'] as int;
        debugPrint('🔗 [FALLBACK] Found laso_id in horoscope_details: $id');
        return id;
      }

      debugPrint('⚠️ [FALLBACK] No laso_id found in horoscope data');
      return null;
    } catch (e) {
      debugPrint('❌ [FALLBACK] Error extracting laso_id from horoscope data: $e');
      return null;
    }
  }

  /// Check if this is an existing horoscope (has data but no apiResponse)
  bool _isExistingHoroscope() {
    // If we have name and birth data, this is likely an existing horoscope
    if (name.value.isNotEmpty && birthDate.value != null) {
      return true;
    }

    // If we have horoscope data, this is likely existing
    if (horoscopeData.value.isNotEmpty) {
      return true;
    }

    // If we have image URL or local path, this is likely existing
    if (imageUrl.value.isNotEmpty || localImagePath.value.isNotEmpty) {
      return true;
    }

    return false;
  }

  /// Extract laso_id from apiResponse if available
  void _extractLasoIdFromApiResponse(HoroscopeResponse apiResponse) {
    if (apiResponse.lasoId != null) {
      lasoId.value = apiResponse.lasoId;
      debugPrint('🔗 [API RESPONSE] Extracted laso_id: ${lasoId.value}');
    }
  }

  /// Initialize cache system safely
  Future<void> _initializeCacheSystem() async {
    try {
      // Test cache availability with a simple operation
      await _testCacheAvailability();
      debugPrint('✅ [CACHE] Cache system initialized successfully');
    } catch (e) {
      debugPrint('⚠️ [CACHE] Cache unavailable, proceeding with URL-only mode: $e');
      cacheAvailable.value = false;
    }
  }

  /// Test if cache system is available
  Future<void> _testCacheAvailability() async {
    // Simple test to check if we can access file system
    final tempDir = Directory.systemTemp;
    if (!await tempDir.exists()) {
      throw Exception('File system not accessible');
    }

    // Test if we can create a temporary file
    final testFile = File('${tempDir.path}/test_${DateTime.now().millisecondsSinceEpoch}.tmp');
    try {
      await testFile.writeAsString('test');
      await testFile.delete();
      cacheAvailable.value = true;
    } catch (e) {
      cacheAvailable.value = false;
      throw Exception('Cannot write to file system: $e');
    }
  }

  /// Handle initialization failure gracefully
  void _handleInitializationFailure(dynamic error) {
    debugPrint('🔄 [INIT FALLBACK] Falling back to basic mode due to: $error');

    // Disable cache functionality
    cacheAvailable.value = false;

    // Set basic error state
    imageError.value = 'Khởi tạo không hoàn chỉnh - một số tính năng có thể bị hạn chế';

    // Try basic image generation without cache
    _generateHoroscopeImageBasic();
  }

  /// Safe generate horoscope image with error boundary
  Future<void> _safeGenerateHoroscopeImage() async {
    try {
      await _generateHoroscopeImageWithRetry();
    } catch (e) {
      debugPrint('❌ [SAFE GEN] Failed to generate image safely: $e');
      _handleImageGenerationFailure(e);
    }
  }

  /// Generate horoscope image with retry logic
  Future<void> _generateHoroscopeImageWithRetry({int maxRetries = 3}) async {
    if (birthDate.value == null || name.value.isEmpty || gender.value.isEmpty) {
      imageError.value = 'Thiếu thông tin để tạo lá số';
      return;
    }

    isGeneratingImage.value = true;
    imageError.value = '';

    try {
      final result = await HoroscopeCreationService.createHoroscopeWithRetry(
        name: name.value,
        gender: gender.value,
        birthDate: birthDate.value!,
        birthHour: birthHour.value,
        viewYear: viewYear.value,
        maxRetries: maxRetries,
        onRetry: (attempt) {
          retryCount.value = attempt;
        },
      );

      if (result.success) {
        imageUrl.value = result.imageUrl!;
        hasImage.value = true;
        horoscopeData.value = result.horoscopeDetails!;

        // ✅ Extract and save laso_id from successful creation
        if (result.response?.lasoId != null) {
          lasoId.value = result.response!.lasoId;
          debugPrint('🔗 [RETRY GEN] Extracted laso_id: ${lasoId.value}');
        }

        _saveImageMetadataToStorage();
        await _safeUpdateCungMenhAndCungThan(result.horoscopeDetails!);

        // Download and cache image locally in background
        if (cacheAvailable.value) {
          _safeDownloadAndCacheImage(result.imageUrl!);
        }
      } else {
        imageError.value = result.errorMessage ?? 'Không thể tạo lá số';
      }
    } catch (e) {
      debugPrint('❌ [RETRY GEN] $e');
      imageError.value = 'Không thể tải lá số. Vui lòng thử lại.';
    } finally {
      isGeneratingImage.value = false;
      retryCount.value = 0;
    }
  }

  /// Basic image generation without cache
  void _generateHoroscopeImageBasic() {
    if (birthDate.value == null || name.value.isEmpty || gender.value.isEmpty) {
      imageError.value = 'Thiếu thông tin để tạo lá số';
      return;
    }

    // Set a placeholder state
    isGeneratingImage.value = true;
    imageError.value = '';

    // Try simple API call without cache using service
    HoroscopeCreationService.createHoroscopeSimple(
      name: name.value,
      gender: gender.value,
      birthDate: birthDate.value!,
      birthHour: birthHour.value,
      viewYear: viewYear.value,
    ).then((result) {
      if (result.success) {
        imageUrl.value = result.imageUrl!;
        hasImage.value = true;
        horoscopeData.value = result.horoscopeDetails!;
        _updateCungMenhAndCungThanFromApiResponse(result.horoscopeDetails!);
      } else {
        imageError.value = result.errorMessage ?? 'Chế độ cơ bản - vui lòng thử lại sau';
      }
    }).catchError((e) {
      imageError.value = 'Chế độ cơ bản - vui lòng thử lại sau';
    }).whenComplete(() {
      isGeneratingImage.value = false;
    });
  }

  /// Simplified API call + cache once (no retry/complex state)
  Future<void> _generateSimpleHoroscopeImage() async {
    if (birthDate.value == null || name.value.isEmpty || gender.value.isEmpty) {
      imageError.value = 'Thiếu thông tin để tạo lá số';
      return;
    }

    isGeneratingImage.value = true;
    imageError.value = '';

    try {
      final result = await HoroscopeCreationService.createHoroscopeSimple(
        name: name.value,
        gender: gender.value,
        birthDate: birthDate.value!,
        birthHour: birthHour.value,
        viewYear: viewYear.value,
      );

      if (result.success) {
        imageUrl.value = result.imageUrl!;
        hasImage.value = true;
        horoscopeData.value = result.horoscopeDetails!;

        // ✅ Extract and save laso_id from successful creation
        if (result.response?.lasoId != null) {
          lasoId.value = result.response!.lasoId;
          debugPrint('🔗 [SIMPLE GEN] Extracted laso_id: ${lasoId.value}');
        }

        await _updateCungMenhAndCungThanFromApiResponse(result.horoscopeDetails!);

        // Best-effort cache save; ignore errors
        _downloadAndCacheImage(result.imageUrl!);

        // API calls moved to horoscope_confirmation_dialog.dart
      } else {
        imageError.value = result.errorMessage ?? 'Không thể tạo lá số';
      }
    } catch (e) {
      debugPrint('❌ [SIMPLE GEN] $e');
      imageError.value = 'Không thể tải lá số. Vui lòng thử lại.';
    } finally {
      isGeneratingImage.value = false;
    }
  }

  /// Handle image generation failure
  void _handleImageGenerationFailure(dynamic error) {
    imageError.value = 'Không thể tạo lá số - vui lòng thử lại sau';
    hasImage.value = false;

    debugPrint('🔄 [IMG FALLBACK] Image generation failed, providing user guidance');

    // Show helpful guidance to user
    Get.snackbar(
      'Thông báo',
      'Không thể tạo lá số lúc này. Vui lòng kiểm tra kết nối mạng và thử lại.',
      backgroundColor: Colors.orange,
      colorText: Colors.white,
      snackPosition: SnackPosition.TOP,
      duration: const Duration(seconds: 3),
    );
  }


  /// Safe download and cache image locally
  Future<void> _safeDownloadAndCacheImage(String url) async {
    if (!cacheAvailable.value) {
      debugPrint('📵 [CACHE] Cache unavailable, skipping download');
      return;
    }

    try {
      await _downloadAndCacheImageWithTimeout(url);
    } catch (e) {
      debugPrint('⚠️ [CACHE SAFE] Cache download failed safely: $e');
      // Non-critical error, continue with URL-based display
      // Don't disable cache entirely, just skip this operation
    }
  }

  /// Download and cache image with proper timeout and error handling
  Future<void> _downloadAndCacheImageWithTimeout(String url) async {
    if (url.isEmpty) {
      throw Exception('Empty URL provided');
    }

    final dio = Dio();

    try {
      // Download with timeout
      final response = await dio.get(
        url,
        options: Options(
          responseType: ResponseType.bytes,
          sendTimeout: const Duration(seconds: 20),
          receiveTimeout: const Duration(seconds: 20),
        ),
      ).timeout(const Duration(seconds: 30));

      if (response.statusCode == 200 && response.data != null) {
        final bytes = Uint8List.fromList(response.data as List<int>);

        if (bytes.isEmpty) {
          throw Exception('Empty image data received');
        }

        await _saveImageToCache(bytes);
      } else {
        throw Exception('Invalid response: ${response.statusCode}');
      }
    } on DioException catch (e) {
      throw Exception('Network error: ${e.message}');
    } on TimeoutException catch (e) {
      throw Exception('Download timeout: ${e.message}');
    } catch (e) {
      throw Exception('Download failed: $e');
    } finally {
      dio.close(force: true);
    }
  }

  /// Lightweight wrapper used by simple flow; ignores cache errors
  Future<void> _downloadAndCacheImage(String url) async {
    if (!cacheAvailable.value) return;
    try {
      await _downloadAndCacheImageWithTimeout(url);
    } catch (e) {
      debugPrint('⚠️ [CACHE SIMPLE] Failed to save image cache: $e');
    }
  }

  /// Save image bytes to cache with proper error handling
  Future<void> _saveImageToCache(Uint8List bytes) async {
    if (!cacheAvailable.value) {
      throw Exception('Cache system not available');
    }

    try {
      // Generate unique filename
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final cleanName = name.value.replaceAll(RegExp(r'[^\w\s-]'), '').replaceAll(RegExp(r'\s+'), '_');
      final filename = 'horoscope_${cleanName}_$timestamp.png';

      // Get local path with error handling
      final pathResult = _safeGetPathForNewImage(filename);
      if (pathResult == null) {
        throw Exception('Could not resolve cache path');
      }

      final (absolutePath, relativePath) = pathResult;

      // Create directory if it doesn't exist
      final file = File(absolutePath);
      final directory = file.parent;

      if (!await directory.exists()) {
        await directory.create(recursive: true);
      }

      // Save file with atomic write
      final tempFile = File('$absolutePath.tmp');
      await tempFile.writeAsBytes(bytes);
      await tempFile.rename(absolutePath);

      // Update local path only after successful save
      localImagePath.value = relativePath;
      _saveImageMetadataToStorage();

      debugPrint('✅ [CACHE] Saved image: $relativePath (${(bytes.length / 1024).toStringAsFixed(2)} KB)');
    } catch (e) {
      // Try to clean up temp file
      try {
        final tempFile = File('${Directory.systemTemp.path}/horoscope_temp_${DateTime.now().millisecondsSinceEpoch}.png.tmp');
        if (await tempFile.exists()) {
          await tempFile.delete();
        }
      } catch (_) {
        // Ignore cleanup errors
      }

      throw Exception('Failed to save image to cache: $e');
    }
  }

  /// Safe wrapper for HoroscopeImagePathResolver.getPathForNewImage
  (String, String)? _safeGetPathForNewImage(String filename) {
    try {
      return HoroscopeImagePathResolver.getPathForNewImage(filename);
    } catch (e) {
      debugPrint('⚠️ [PATH] Could not get path for image: $e');
      return null;
    }
  }

  /// Handle download action with gallery save and debounce protection
  void handleDownload() async {
    try {
      await _safeHandleDownload();
    } catch (e) {
      debugPrint('❌ [DOWNLOAD SAFE] Critical download error: $e');
      _handleDownloadFailure(e);
    }
  }

  /// Safe download handler with comprehensive error boundary
  Future<void> _safeHandleDownload() async {
    // Prevent multiple taps within 3 seconds
    final now = DateTime.now();
    if (isDownloading.value ||
        (_lastDownloadTime != null &&
            now.difference(_lastDownloadTime!).inSeconds < 3)) {
      debugPrint('Download already in progress or too soon after last download, ignoring tap');
      return;
    }

    // Check if we have any image source available (URL or local path)
    if (!hasImage.value && imageUrl.value.isEmpty && localImagePath.value.isEmpty) {
      Get.snackbar(
        'Thông báo',
        'Chưa có lá số để tải xuống. Vui lòng đợi lá số được tạo xong.',
        backgroundColor: Colors.orange,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 3),
      );
      return;
    }

    isDownloading.value = true;

    try {
      debugPrint('🚀 Starting download process...');

      // Give UI time to show "Đang tải..." state
      await Future.delayed(const Duration(milliseconds: 100));

      // Use the new ImageDownloadService
      final result = await ImageDownloadService.downloadHoroscopeImage(
        imageUrl: imageUrl.value,
        localImagePath: localImagePath.value.isNotEmpty ? localImagePath.value : null,
        name: name.value,
        birthDate: birthDate.value,
        birthHour: birthHour.value,
      );

      if (result['success'] == true) {
        // Record download time and start cooldown
        _lastDownloadTime = DateTime.now();
        _startCooldownTimer();

        // Show success dialog using service
        ImageDownloadService.showSuccessDialog(
          title: 'Thành công!',
          message: result['message'] ?? 'Lá số đã được lưu thành công!',
          detailMessage: result['detailMessage'],
        );

        debugPrint('✅ Download completed successfully: ${result['savedPath']}');
      } else {
        throw Exception(result['message'] ?? 'Download failed');
      }
    } catch (e) {
      rethrow; // Re-throw for safe handler
    } finally {
      isDownloading.value = false;
    }
  }




  /// Handle download failure gracefully
  void _handleDownloadFailure(dynamic error) {
    final errorMessage = _getDownloadErrorMessage(error);

    debugPrint('❌ [DOWNLOAD FAIL] $errorMessage');

    // Use service error dialog for consistency
    ImageDownloadService.showErrorDialog(
      title: 'Lỗi tải xuống',
      message: errorMessage,
    );

    // Reset download state
    isDownloading.value = false;
  }

  /// Get specific error message for download failures
  String _getDownloadErrorMessage(dynamic error) {
    final errorString = error.toString().toLowerCase();

    if (errorString.contains('permission') || errorString.contains('access')) {
      return 'Không có quyền truy cập bộ nhớ. Vui lòng cấp quyền trong Cài đặt.';
    } else if (errorString.contains('space') || errorString.contains('storage')) {
      return 'Không đủ dung lượng để lưu file. Vui lòng giải phóng bộ nhớ.';
    } else if (errorString.contains('network') || errorString.contains('connection')) {
      return 'Lỗi kết nối mạng. Vui lòng kiểm tra internet và thử lại.';
    } else if (errorString.contains('timeout')) {
      return 'Hết thời gian chờ tải xuống. Vui lòng thử lại.';
    } else if (errorString.contains('thư mục tải xuống')) {
      return 'Không thể truy cập thư mục Downloads. Vui lòng thử lại.';
    } else {
      return 'Không thể tải lá số về máy. Vui lòng thử lại sau.';
    }
  }

  /// Navigate back with smart logic based on source
  void navigateBackToResult() async {
    // If coming from horoscope or horoscope_detail, use simple back navigation
    if (source.value == 'horoscope' || source.value == 'horoscope_detail') {
      Get.back();
      return;
    }

    // If coming from horoscope_create (first time user), navigate to horoscope tab
    if (source.value == 'horoscope_create') {
      try {
        // Set the active horoscope based on current data
        if (horoscopeData.value.isNotEmpty || name.value.isNotEmpty) {
          if (Get.isRegistered<HoroscopeController>()) {
            final horoscopeController = Get.find<HoroscopeController>();

            if (horoscopeData.value.isNotEmpty) {
              // Use horoscope data if available
              await horoscopeController.setActiveHoroscopeByData(horoscopeData.value);
            } else if (name.value.isNotEmpty) {
              // Otherwise use name to find and set active horoscope
              horoscopeController.setActiveHoroscopeByName(name.value);
            }
          }
        }
      } catch (e) {
        debugPrint('⚠️ Error setting active horoscope before navigation: $e');
      }

      // Navigate to main screen with horoscope tab selected
      debugPrint('🚀 Navigating to horoscope tab after creating first horoscope');
      Get.offAllNamed('/main', arguments: {'initialTab': 0});
      return;
    }

    // For other sources, use simple back navigation as fallback
    Get.back();
  }

  /// Navigate to interpretation view
  void navigateToInterpretation() async {
    final args = Get.arguments;

    // Pass the original source if coming from horoscope_create, otherwise use horoscope_detail
    final navigationSource =
        source.value == 'horoscope_create' ? 'horoscope_create' : 'horoscope_detail';

    final sheetName = args?['name'] ?? name.value;
    final premiumService = HoroscopePremiumService.instance;
    final isPremiumUnlocked = premiumService.isSheetPremiumUnlocked(sheetName);

    if (isPremiumUnlocked) {
      _goToInterpretation(navigationSource, args, isPremiumAccess: true);
      return;
    }

    final premiumController = PremiumController.instance;
    final premiumStatus = premiumController.premiumStatus;

    switch (premiumStatus) {
      case PremiumStatus.unlimited:
        _goToInterpretation(navigationSource, args, isPremiumAccess: true);
        break;
      case PremiumStatus.limited:
        final remainingSheets = premiumController.horoscopeSheetsCount;
        final confirmed = await PremiumUsageDialog.show(
          sheetName: sheetName,
          remainingSheets: remainingSheets,
          onConfirm: () {},
          onCancel: () {},
        );
        if (confirmed != true) {
          _goToInterpretation(navigationSource, args, isPremiumAccess: false);
          return;
        }
        final success = await premiumController.useHoroscopeSheet();
        if (success) {
          await premiumService.markSheetAsPremium(sheetName);
          _goToInterpretation(navigationSource, args, isPremiumAccess: true);
        } else {
          debugPrint('❌ Failed to use premium sheet');
        }
        break;
      case PremiumStatus.free:
        _goToInterpretation(navigationSource, args, isPremiumAccess: false);
        break;
    }
  }

  void _goToInterpretation(
    String navigationSource,
    dynamic args, {
    required bool isPremiumAccess,
  }) {
    Get.toNamed('/horoscope-interpretation', arguments: {
      'source': navigationSource,
      'name': args?['name'] ?? name.value,
      'gender': args?['gender'] ?? gender.value,
      'birthDate': args?['birthDate'],
      'birthHour': args?['birthHour'],
      'birthPlace': args?['birthPlace'] ?? birthPlace.value,
      'viewYear': args?['viewYear'],
      'horoscopeData': horoscopeData.value,
      'imageUrl': imageUrl.value,
      'localImagePath': localImagePath.value,
      'isPremiumAccess': isPremiumAccess,
      'lasoId': lasoId.value, // ✅ Pass real laso_id to palace detail
    });
  }

  /// Handle loading new image from API (refresh functionality)
  Future<void> handleLoadNewImage() async {
    if (isLoadingNewImage.value) return;

    // Validate required data
    if (birthDate.value == null || name.value.isEmpty || gender.value.isEmpty) {
      Get.snackbar(
        'Lỗi',
        'Không đủ thông tin để tạo lá số mới. Vui lòng thử lại từ màn hình chính.',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 3),
      );
      return;
    }

    isLoadingNewImage.value = true;

    try {
      debugPrint('🚀 [NEW IMAGE] Starting fresh API call...');

      // Show loading dialog
      Get.dialog(
        PopScope(
          canPop: false,
          child: _buildLoadingDialog('Đang tạo lá số mới', 'Vui lòng đợi trong giây lát...'),
        ),
        barrierDismissible: false,
      );

      // Use HoroscopeCreationService to create fresh horoscope
      final result = await HoroscopeCreationService.createFreshHoroscope(
        name: name.value,
        gender: gender.value,
        birthDate: birthDate.value!,
        birthHour: birthHour.value,
        viewYear: viewYear.value,
      );

      // Close loading dialog
      Get.back();

      if (result.success) {
        debugPrint('✅ [NEW IMAGE] Got fresh image URL: ${result.imageUrl}');

        // Update image URL
        imageUrl.value = result.imageUrl!;
        hasImage.value = true;

        // Update horoscope data
        horoscopeData.value = result.horoscopeDetails!;

        // ✅ Extract and save laso_id from successful refresh
        if (result.response?.lasoId != null) {
          lasoId.value = result.response!.lasoId;
          debugPrint('🔗 [NEW IMAGE] Extracted laso_id: ${lasoId.value}');
        }

        // ✅ Parse and update Cung Mệnh & Cung Thân from API response
        await _safeUpdateCungMenhAndCungThan(result.horoscopeDetails!);

        // Download and cache image locally in background (only if cache is available)
        if (cacheAvailable.value) {
          _safeDownloadAndCacheImage(result.imageUrl!);
        }

        // API calls moved to horoscope_confirmation_dialog.dart

        // Show success message
        Get.snackbar(
          'Thành công',
          'Đã tải ảnh lá số mới',
          backgroundColor: Colors.green,
          colorText: Colors.white,
          icon: const Icon(Icons.check_circle, color: Colors.white),
          snackPosition: SnackPosition.TOP,
          duration: const Duration(seconds: 2),
        );
      } else {
        throw Exception(result.errorMessage ?? 'Không thể tạo lá số mới');
      }
    } catch (e) {
      debugPrint('❌ [NEW IMAGE] Failed: $e');

      // Close loading dialog if still open
      if (Get.isDialogOpen == true) {
        Get.back();
      }

      Get.snackbar(
        'Lỗi',
        'Không thể tạo lá số mới. Vui lòng thử lại.',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        icon: const Icon(Icons.error_outline, color: Colors.white),
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 3),
      );
    } finally {
      isLoadingNewImage.value = false;
    }
  }

  /// Handle share functionality with comprehensive image resolution
  Future<void> handleShare() async {
    try {
      debugPrint('📤 [SHARE] Starting share process...');

      // Prepare share message
      String message = 'Tử vi tổng quan - ${name.value}';

      // Add birth info if available
      final birthDateValue = birthDate.value;
      if (birthDateValue != null) {
        final dateStr = '${birthDateValue.day}/${birthDateValue.month}/${birthDateValue.year}';
        message += '\nNgày sinh: $dateStr';
      }

      final birthHourValue = birthHour.value;
      if (birthHourValue.isNotEmpty) {
        message += ' - $birthHourValue';
      }

      message += '\nTừ ứng dụng Tư Vi Đại Cát';

      Uint8List? imageBytes;

      // Try local file first if available
      final localImagePathValue = localImagePath.value;
      if (localImagePathValue.isNotEmpty) {
        try {
          final localFile = File(localImagePathValue);
          if (await localFile.exists()) {
            debugPrint('⚡ [SHARE] Using cached local image: ${localFile.path}');
            imageBytes = await localFile.readAsBytes();
            debugPrint('✅ [SHARE] Loaded ${(imageBytes.length / 1024).toStringAsFixed(2)} KB from cache');
          }
        } catch (e) {
          debugPrint('⚠️ [SHARE] Failed to read local file: $e');
        }
      }

      // Download from network if no local file
      if (imageBytes == null) {
        final imageUrlValue = imageUrl.value;
        if (imageUrlValue.isEmpty) {
          Get.snackbar(
            'Lỗi chia sẻ',
            'Không có ảnh để chia sẻ',
            backgroundColor: Colors.red,
            colorText: Colors.white,
            icon: const Icon(Icons.error_outline, color: Colors.white),
            duration: const Duration(seconds: 2),
          );
          return;
        }

        // Show loading dialog with custom UI
        Get.dialog(
          PopScope(
            canPop: false,
            child: Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFFF8F9FF),
                      Color(0xFFFFFFFF),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFF6172F3),
                            Color(0xFF3538CD),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: const Padding(
                        padding: EdgeInsets.all(16),
                        child: CircularProgressIndicator(
                          strokeWidth: 3,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Đang tải ảnh',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1A1A1A),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Vui lòng đợi trong giây lát...',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF666666),
                        height: 1.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
          barrierDismissible: false,
        );

        try {
          debugPrint('📥 [SHARE] Downloading from network: $imageUrlValue');
          final dio = Dio();
          final response = await dio.get(
            imageUrlValue,
            options: Options(responseType: ResponseType.bytes),
          );

          if (response.statusCode == 200) {
            imageBytes = Uint8List.fromList(response.data as List<int>);
            debugPrint('🔽 [SHARE] Downloaded ${(imageBytes.length / 1024).toStringAsFixed(2)} KB');
          } else {
            throw Exception('HTTP ${response.statusCode}');
          }
        } catch (e) {
          debugPrint('❌ [SHARE] Download failed: $e');
          // Close loading dialog
          Get.back();

          Get.snackbar(
            'Lỗi tải ảnh',
            'Không thể tải ảnh từ server. Vui lòng thử lại.',
            backgroundColor: Colors.red,
            colorText: Colors.white,
            icon: const Icon(Icons.error_outline, color: Colors.white),
            duration: const Duration(seconds: 3),
          );
          return;
        }

        // Close loading dialog
        Get.back();
      }

      // Share image bytes
      final fileName = 'horoscope_${name.value}_${DateTime.now().millisecondsSinceEpoch}.png';

      try {
        await Share.shareXFiles(
          [
            XFile.fromData(
              imageBytes,
              mimeType: 'image/png',
              name: fileName,
            )
          ],
          text: message,
          subject: 'Tử vi tổng quan - ${name.value}',
        );

        debugPrint('✅ [SHARE] Share completed successfully');
      } on MissingPluginException catch (e) {
        debugPrint('⚠️ [SHARE] Plugin not available: $e');

        // Show user-friendly message for missing plugin
        Get.snackbar(
          'Tính năng đang phát triển',
          'Chức năng chia sẻ sẽ được cập nhật trong phiên bản tiếp theo.',
          backgroundColor: Colors.orange,
          colorText: Colors.white,
          icon: const Icon(Icons.info_outline, color: Colors.white),
          duration: const Duration(seconds: 3),
        );
        return; // Exit early to prevent showing generic error
      } catch (shareError) {
        debugPrint('❌ [SHARE] Share operation failed: $shareError');
        rethrow; // Let the outer catch handle other errors
      }
    } catch (e) {
      debugPrint('❌ [SHARE] Error sharing horoscope: $e');
      Get.snackbar(
        'Lỗi chia sẻ',
        'Không thể chia sẻ tử vi. Vui lòng thử lại.',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        icon: const Icon(Icons.error_outline, color: Colors.white),
        duration: const Duration(seconds: 2),
      );
    }
  }

  /// TODO: Request photo permission when packages are available
  // Future<String> _requestPhotoPermission() async {
  //   // Implementation will be added when gal and permission_handler packages are available
  //   return 'granted';
  // }

  /// Start cooldown countdown timer
  void _startCooldownTimer() {
    const cooldownDuration = 3; // 3 seconds cooldown
    cooldownSeconds.value = cooldownDuration;

    // Countdown every second
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 1));
      cooldownSeconds.value--;
      return cooldownSeconds.value > 0; // Continue until 0
    });
  }

  /// Build loading dialog
  Widget _buildLoadingDialog(String title, String message) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [
              Color(0xFFF8F9FF), // Light blue bg
              Color(0xFFFFFFFF), // White
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Animated gradient circle with loading indicator
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF6BA0F4), // Blue
                    Color(0xFF437AEE), // Dark blue
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF6BA0F4).withValues(alpha: 0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: const Padding(
                padding: EdgeInsets.all(20),
                child: CircularProgressIndicator(
                  strokeWidth: 4,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
            ),
            const SizedBox(height: 24),
            // Title
            Text(
              title,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1A1A1A),
                fontFamily: 'SVN-Gilroy',
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            // Message
            Text(
              message,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: Color(0xFF666666),
                fontFamily: 'SVN-Gilroy',
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            // Additional info
            const Text(
              'Hệ thống đang xử lý và tạo ảnh...',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w400,
                color: Color(0xFF999999),
                fontFamily: 'SVN-Gilroy',
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  /// Safe update Cung Mệnh & Cung Thân from API response and save to storage
  Future<void> _safeUpdateCungMenhAndCungThan(Map<String, dynamic> apiData) async {
    try {
      await _updateCungMenhAndCungThanFromApiResponse(apiData);
    } catch (e) {
      debugPrint('❌ [UPDATE CUNG SAFE] Failed safely: $e');
      // Don't crash on this, just log and continue
    }
  }

  /// Update Cung Mệnh & Cung Thân from API response and save to storage
  Future<void> _updateCungMenhAndCungThanFromApiResponse(Map<String, dynamic> apiData) async {
    if (apiData.isEmpty) {
      debugPrint('⚠️ [UPDATE CUNG] Empty API data provided');
      return;
    }

    try {
      debugPrint('🔍 [UPDATE CUNG] Processing API data for Cung Mệnh & Cung Thân...');

      // Extract cung mệnh and cung thân from API response with error handling
      final extractedCungMenh = _safeExtractCungMenhFromApiData(apiData);
      final extractedCungThan = _safeExtractCungThanFromApiData(apiData);

      debugPrint('🔮 [UPDATE CUNG] Extracted - Cung Mệnh: $extractedCungMenh, Cung Thân: $extractedCungThan');

      // Update reactive values
      cungMenh.value = extractedCungMenh;
      cungThan.value = extractedCungThan;

      // Save to storage if we can identify the horoscope item
      await _safeToStorage(extractedCungMenh, extractedCungThan);

    } catch (e) {
      debugPrint('❌ [UPDATE CUNG] Error updating from API: $e');
      // Set default values on error
      if (cungMenh.value.isEmpty) cungMenh.value = 'Vô chính diệu';
      if (cungThan.value.isEmpty) cungThan.value = 'Mệnh';
    }
  }

  /// Safe wrapper for extracting Cung Mệnh from API data
  String _safeExtractCungMenhFromApiData(Map<String, dynamic> data) {
    try {
      return _extractCungMenhFromApiData(data);
    } catch (e) {
      debugPrint('❌ [EXTRACT MỆNH SAFE] Failed safely: $e');
      return 'Vô chính diệu';
    }
  }

  /// Extract Cung Mệnh from API data
  String _extractCungMenhFromApiData(Map<String, dynamic> data) {
    if (data.isEmpty) return 'Vô chính diệu';

    try {
      // Look for palace data in different possible locations
      Map<String, dynamic>? palaces = _findPalacesInApiData(data);

      if (palaces == null) {
        debugPrint('⚠️ [EXTRACT MỆNH] No palaces found in API data');
        return 'Vô chính diệu';
      }

      debugPrint('🔍 [EXTRACT MỆNH] Found palaces: ${palaces.keys}');

      // Find palace with MỆNH function
      for (String key in palaces.keys) {
        final palaceInfo = palaces[key];
        if (palaceInfo is! Map<String, dynamic>) continue;

        final cungChucNang = palaceInfo['cung_chuc_nang']?.toString() ?? '';

        // Check if this palace has MỆNH function
        if (cungChucNang.contains('MỆNH')) {
          debugPrint('✅ [EXTRACT MỆNH] Found MỆNH palace: $key');

          // Get first main star name
          final starName = _extractMainStarFromPalace(palaceInfo);
          if (starName.isNotEmpty) {
            debugPrint('✅ [EXTRACT MỆNH] Found main star: $starName');
            return starName;
          }

          debugPrint('⚠️ [EXTRACT MỆNH] MỆNH palace found but no main star');
          return 'Vô chính diệu';
        }
      }

      debugPrint('❌ [EXTRACT MỆNH] No MỆNH palace found');
      return 'Vô chính diệu';
    } catch (e) {
      debugPrint('❌ [EXTRACT MỆNH] Error: $e');
      return 'Vô chính diệu';
    }
  }

  /// Safe wrapper for extracting Cung Thân from API data
  String _safeExtractCungThanFromApiData(Map<String, dynamic> data) {
    try {
      return _extractCungThanFromApiData(data);
    } catch (e) {
      debugPrint('❌ [EXTRACT THÂN SAFE] Failed safely: $e');
      return 'Mệnh';
    }
  }

  /// Extract Cung Thân from API data
  String _extractCungThanFromApiData(Map<String, dynamic> data) {
    if (data.isEmpty) return 'Mệnh';

    try {
      // Look for palace data in different possible locations
      Map<String, dynamic>? palaces = _findPalacesInApiData(data);

      if (palaces == null) {
        debugPrint('⚠️ [EXTRACT THÂN] No palaces found in API data');
        return 'Mệnh';
      }

      debugPrint('🔍 [EXTRACT THÂN] Found palaces: ${palaces.keys}');

      // Find palace with (THÂN) indicator
      for (String key in palaces.keys) {
        final palaceInfo = palaces[key];
        if (palaceInfo is! Map<String, dynamic>) continue;

        final cungChucNang = palaceInfo['cung_chuc_nang']?.toString() ?? '';

        // Check if this palace has (THÂN) indicator
        if (cungChucNang.contains('(THÂN)')) {
          debugPrint('✅ [EXTRACT THÂN] Found THÂN palace: $key');

          // Extract palace name by removing (THÂN)
          String palaceName = cungChucNang.replaceAll('(THÂN)', '').trim();
          if (palaceName.isNotEmpty) {
            debugPrint('✅ [EXTRACT THÂN] Extracted palace name: $palaceName');
            return palaceName;
          }
        }
      }

      debugPrint('❌ [EXTRACT THÂN] No THÂN palace found');
      return 'Mệnh';
    } catch (e) {
      debugPrint('❌ [EXTRACT THÂN] Error: $e');
      return 'Mệnh';
    }
  }

  /// Helper method to find palaces data in API response
  Map<String, dynamic>? _findPalacesInApiData(Map<String, dynamic> data) {
    try {
      // Strategy 1: Direct palaces key
      if (data.containsKey('palaces') && data['palaces'] is Map<String, dynamic>) {
        return data['palaces'] as Map<String, dynamic>;
      }

      // Strategy 2: Nested in laso_details
      if (data.containsKey('laso_details') && data['laso_details'] is Map<String, dynamic>) {
        final lasoDetails = data['laso_details'] as Map<String, dynamic>;
        if (lasoDetails.containsKey('palaces') && lasoDetails['palaces'] is Map<String, dynamic>) {
          return lasoDetails['palaces'] as Map<String, dynamic>;
        }
      }

      // Strategy 3: Nested in data.laso_details
      if (data.containsKey('data') && data['data'] is Map<String, dynamic>) {
        final innerData = data['data'] as Map<String, dynamic>;
        if (innerData.containsKey('laso_details') && innerData['laso_details'] is Map<String, dynamic>) {
          final lasoDetails = innerData['laso_details'] as Map<String, dynamic>;
          if (lasoDetails.containsKey('palaces') && lasoDetails['palaces'] is Map<String, dynamic>) {
            return lasoDetails['palaces'] as Map<String, dynamic>;
          }
        }
      }

      return null;
    } catch (e) {
      debugPrint('⚠️ [FIND PALACES] Error finding palaces: $e');
      return null;
    }
  }

  /// Helper method to extract main star name from palace info
  String _extractMainStarFromPalace(Map<String, dynamic> palaceInfo) {
    try {
      final chinhTinh = palaceInfo['chinh_tinh'];
      if (chinhTinh is List && chinhTinh.isNotEmpty) {
        final firstStar = chinhTinh[0];
        if (firstStar is Map<String, dynamic>) {
          final starName = firstStar['name']?.toString() ?? '';
          return starName.trim();
        } else if (firstStar is String) {
          return firstStar.trim();
        }
      }
      return '';
    } catch (e) {
      debugPrint('⚠️ [EXTRACT STAR] Error extracting main star: $e');
      return '';
    }
  }

  /// Safe save to storage with error boundary
  Future<void> _safeToStorage(String cungMenh, String cungThan) async {
    try {
      await _saveToStorage(cungMenh, cungThan);
    } catch (e) {
      debugPrint('❌ [SAVE STORAGE SAFE] Failed safely: $e');
      // Don't crash on storage errors, just continue
    }
  }

  /// Save updated cung mệnh and cung thân to storage
  Future<void> _saveToStorage(String cungMenh, String cungThan) async {
    if (cungMenh.isEmpty || cungThan.isEmpty) {
      debugPrint('⚠️ [SAVE STORAGE] Empty values provided');
      return;
    }

    try {
      final storageService = HoroscopeStorageService.instance;

      // Get horoscope list with timeout
      final horoscopeList = await storageService.loadHoroscopeList()
          .timeout(const Duration(seconds: 10));

      if (horoscopeList.isEmpty) {
        debugPrint('⚠️ [SAVE STORAGE] No horoscope items found in storage');
        return;
      }

      // Find matching item with null safety
      SavedHoroscopeItem? targetItem = _findMatchingHoroscopeItem(horoscopeList);

      if (targetItem != null) {
        await _updateHoroscopeItem(targetItem, cungMenh, cungThan, storageService);
        debugPrint('✅ [SAVE STORAGE] Updated horoscope item with Cung Mệnh: $cungMenh, Cung Thân: $cungThan');
      } else {
        debugPrint('⚠️ [SAVE STORAGE] Could not find matching horoscope item to update');
      }

    } catch (e) {
      debugPrint('❌ [SAVE STORAGE] Error saving to storage: $e');
      // Don't throw, just log for non-critical operation
    }
  }

  /// Find matching horoscope item with null safety
  SavedHoroscopeItem? _findMatchingHoroscopeItem(List<SavedHoroscopeItem> horoscopeList) {
    try {
      final targetName = name.value;
      final targetBirthDate = birthDate.value;

      if (targetName.isEmpty || targetBirthDate == null) {
        return null;
      }

      for (final item in horoscopeList) {
        if (item.name == targetName &&
            item.birthDate.year == targetBirthDate.year &&
            item.birthDate.month == targetBirthDate.month &&
            item.birthDate.day == targetBirthDate.day) {
          return item;
        }
      }

      return null;
    } catch (e) {
      debugPrint('⚠️ [FIND ITEM] Error finding matching item: $e');
      return null;
    }
  }

  /// Update horoscope item in storage
  Future<void> _updateHoroscopeItem(
    SavedHoroscopeItem targetItem,
    String cungMenh,
    String cungThan,
    HoroscopeStorageService storageService,
  ) async {
    try {
      final updatedItem = targetItem.copyWith(
        cungMenh: cungMenh,
        cungThan: cungThan,
        horoscopeData: horoscopeData.value.isNotEmpty ? horoscopeData.value : null,
        imageUrl: imageUrl.value.isNotEmpty ? imageUrl.value : null,
        localImagePath: localImagePath.value.isNotEmpty ? localImagePath.value : null,
        lasoId: lasoId.value, // ← Include laso_id in updates
      );

      await storageService.updateHoroscopeItem(targetItem.id, updatedItem)
          .timeout(const Duration(seconds: 10));

      // Refresh horoscope controller if it exists (safe)
      await _safeRefreshHoroscopeController();
    } catch (e) {
      throw Exception('Failed to update horoscope item: $e');
    }
  }

  Future<void> _saveImageMetadataToStorage() async {
    if (name.value.isEmpty || birthDate.value == null) {
      return;
    }

    try {
      final storageService = HoroscopeStorageService.instance;
      final horoscopeList = await storageService.loadHoroscopeList();
      final targetItem = _findMatchingHoroscopeItem(horoscopeList);
      if (targetItem == null) return;

      final updatedItem = targetItem.copyWith(
        imageUrl: imageUrl.value.isNotEmpty ? imageUrl.value : null,
        localImagePath: localImagePath.value.isNotEmpty ? localImagePath.value : null,
      );
      await storageService.updateHoroscopeItem(targetItem.id, updatedItem);
    } catch (e) {
      debugPrint('⚠️ [SAVE IMAGE] Error saving image metadata: $e');
    }
  }

  /// Safe refresh of horoscope controller
  Future<void> _safeRefreshHoroscopeController() async {
    try {
      if (Get.isRegistered<HoroscopeController>()) {
        final horoscopeController = Get.find<HoroscopeController>();
        await horoscopeController.refreshData()
            .timeout(const Duration(seconds: 5));
      }
    } catch (e) {
      debugPrint('⚠️ [REFRESH CONTROLLER] Could not refresh horoscope controller: $e');
      // Non-critical, just continue
    }
  }

  /// Generate tổng quan from local horoscope data (for old horoscopes without laso_id)
  Future<void> _generateTongQuanFromLocalData() async {
    if (horoscopeData.value.isEmpty) {
      debugPrint('❌ [LOCAL DATA] No horoscope data available for tổng quan generation');
      tongQuanError.value = 'Không có dữ liệu lá số để tạo tổng quan';
      return;
    }

    debugPrint('🚀 [LOCAL DATA] Generating tổng quan from local horoscope data...');

    // Set loading state
    isLoadingTongQuan.value = true;
    tongQuanError.value = '';
    tongQuanGenerated.value = false;

    try {
      // Create mock response from local data
      final mockResponse = HoroscopeResponse(
        success: true,
        lasoId: DateTime.now().millisecondsSinceEpoch % 100000, // Mock ID
        data: HoroscopeData(
          horoscopeDetails: horoscopeData.value,
        ),
      );

      // Generate using core logic (without duplicate loading state setting)
      await _generateTongQuanCore(mockResponse);
    } catch (e) {
      debugPrint('❌ [LOCAL DATA] Error: $e');
      tongQuanError.value = 'Không thể tạo tổng quan từ dữ liệu cũ';
      isLoadingTongQuan.value = false;
    }
  }

  /// Generate tổng quan content in background after page load
  Future<void> _generateTongQuanInBackground(HoroscopeResponse response) async {
    debugPrint('🚀 [BACKGROUND] Starting background tổng quan generation...');

    // Start loading state immediately
    isLoadingTongQuan.value = true;
    tongQuanError.value = '';
    tongQuanGenerated.value = false;

    await _generateTongQuanCore(response);
  }

  /// Core tổng quan generation logic
  Future<void> _generateTongQuanCore(HoroscopeResponse response) async {
    try {
      // Add small delay to let UI render first
      await Future.delayed(const Duration(milliseconds: 500));

      final tongQuanResponse = await TongQuanService.generateTongQuan(response)
          .timeout(const Duration(seconds: 60));

      if (tongQuanResponse.success) {
        if (tongQuanResponse.content != null && tongQuanResponse.content!.isNotEmpty) {
          tongQuanContent.value = tongQuanResponse.content!;
          tongQuanGenerated.value = true;
          debugPrint('✅ [BACKGROUND] Tổng quan generation successful: ${tongQuanResponse.content!.length} characters');
        } else {
          tongQuanError.value = 'API trả về thành công nhưng không có nội dung';
          debugPrint('❌ [BACKGROUND] Empty content returned');
        }
      } else {
        final errorMessage = tongQuanResponse.message ?? 'Không thể tạo nội dung tổng quan';
        tongQuanError.value = errorMessage;
        debugPrint('❌ [BACKGROUND] Generation failed: $errorMessage');
      }
    } catch (e) {
      final errorMessage = 'Lỗi khi tạo nội dung tổng quan: $e';
      tongQuanError.value = errorMessage;
      debugPrint('❌ [BACKGROUND] Exception: $e');
    } finally {
      isLoadingTongQuan.value = false;
      debugPrint('🔚 [BACKGROUND] Background generation completed');
    }
  }

  /// Retry generating tổng quan content using current horoscope data
  Future<void> retryGenerateTongQuan() async {
    if (isLoadingTongQuan.value) return;

    debugPrint('🔄 [RETRY] Retrying tổng quan generation...');

    // Clear previous error
    tongQuanError.value = '';

    // Try with different approaches
    if (lasoId.value != null) {
      // If we have laso_id, try fetching from API
      debugPrint('🔄 [RETRY] Retrying with API fetch (laso_id: ${lasoId.value})');
      await _fetchExistingHoroscopeDetail();
    } else if (horoscopeData.value.isNotEmpty) {
      // If we have local data, generate from local
      debugPrint('🔄 [RETRY] Retrying with local data generation');
      await _generateTongQuanFromLocalData();
    } else {
      tongQuanError.value = 'Không có dữ liệu lá số để thử lại';
      debugPrint('❌ [RETRY] No data available for retry');
    }
  }

  /// Extract laso_id from stored horoscope data for retry
  int? _extractLasoIdFromHoroscopeData() {
    try {
      // Try to extract from stored horoscope data if available
      // This is a fallback for retry functionality
      return DateTime.now().millisecondsSinceEpoch % 100000; // Generate a mock ID
    } catch (e) {
      debugPrint('⚠️ [EXTRACT ID] Could not extract laso_id for retry: $e');
      return null;
    }
  }

  /// Fetch existing horoscope detail from API
  Future<void> _fetchExistingHoroscopeDetail() async {
    final currentLasoId = lasoId.value;
    if (currentLasoId == null) {
      imageError.value = 'Không có laso_id để tải thông tin';
      return;
    }

    debugPrint('🔍 [FETCH DETAIL] Fetching existing horoscope detail for laso_id: $currentLasoId');

    isLoadingTongQuan.value = true;
    imageError.value = '';
    tongQuanError.value = '';

    try {
      final result = await HoroscopeDetailService.fetchHoroscopeDetail(currentLasoId);

      if (result.success && result.data != null) {
        final data = result.data!;
        debugPrint('✅ [FETCH DETAIL] Successfully fetched horoscope detail');

        // Update image URL if available
        if (data.imageUrl != null && data.imageUrl!.isNotEmpty) {
          imageUrl.value = data.imageUrl!;
          hasImage.value = true;
          debugPrint('📷 [FETCH DETAIL] Updated image URL: ${data.imageUrl}');
        }

        // Update horoscope data if available
        if (data.horoscopeDetails != null) {
          horoscopeData.value = data.horoscopeDetails!;
          await _safeUpdateCungMenhAndCungThan(data.horoscopeDetails!);
          debugPrint('🔮 [FETCH DETAIL] Updated horoscope data');
        }

        // Update tổng quan content if available
        if (data.tongQuanContent != null && data.tongQuanContent!.isNotEmpty) {
          tongQuanContent.value = data.tongQuanContent!;
          tongQuanGenerated.value = true;
          debugPrint('📝 [FETCH DETAIL] Updated tổng quan content: ${data.tongQuanContent!.length} characters');
        } else {
          tongQuanError.value = 'Chưa có nội dung tổng quan';
          debugPrint('⚠️ [FETCH DETAIL] No tổng quan content available');
        }

        // Download and cache image locally in background if URL is available
        if (data.imageUrl != null && data.imageUrl!.isNotEmpty && cacheAvailable.value) {
          _safeDownloadAndCacheImage(data.imageUrl!);
        }
      } else {
        final errorMessage = result.message ?? 'Không thể tải thông tin lá số';
        imageError.value = errorMessage;
        tongQuanError.value = errorMessage;
        debugPrint('❌ [FETCH DETAIL] Failed to fetch detail: $errorMessage');
      }
    } catch (e) {
      final errorMessage = 'Lỗi khi tải thông tin lá số: $e';
      imageError.value = errorMessage;
      tongQuanError.value = errorMessage;
      debugPrint('❌ [FETCH DETAIL] Exception: $e');
    } finally {
      isLoadingTongQuan.value = false;
    }
  }

  /// Cleanup and disposal
  @override
  void onClose() {
    _initializationTimeout?.cancel();
    super.onClose();
  }
}

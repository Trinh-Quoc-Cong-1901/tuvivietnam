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
import '../../horoscope/controllers/horoscope_controller.dart';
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
      if (args != null && args is Map<String, dynamic>) {
        _parseArguments(args);
      }
      if (imageUrl.value.isEmpty && localImagePath.value.isEmpty) {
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
    for (int i = 0; i < maxRetries; i++) {
      try {
        await _generateHoroscopeImage();
        return; // Success, exit retry loop
      } catch (e) {
        debugPrint('🔄 [RETRY] Image generation attempt ${i + 1} failed: $e');

        if (i < maxRetries - 1) {
          // Wait with exponential backoff
          final delay = Duration(seconds: (i + 1) * 2);
          await Future.delayed(delay);
          retryCount.value = i + 1;
        } else {
          // Final attempt failed
          rethrow;
        }
      }
    }
  }

  /// Generate horoscope image using API
  Future<void> _generateHoroscopeImage() async {
    if (birthDate.value == null || name.value.isEmpty || gender.value.isEmpty) {
      imageError.value = 'Thiếu thông tin để tạo lá số';
      return;
    }

    isGeneratingImage.value = true;
    imageError.value = '';

    try {
      final apiService = HoroscopeApiService();

      // Create API input
      final input = HoroscopeInput(
        hoTen: name.value,
        gioiTinh: gender.value,
        namXem: viewYear.value,
        dlNgay: birthDate.value!.day,
        dlThang: birthDate.value!.month,
        dlNam: birthDate.value!.year,
        dlGio: HoroscopeApiService.getHourFromString(birthHour.value),
        dlPhut: HoroscopeApiService.getMinuteFromString(birthHour.value),
        location: HoroscopeApiService.getLocation(birthDate.value!.year),
      );

      // Call API with timeout
      final response = await apiService.createHoroscope(input)
          .timeout(const Duration(seconds: 30));

      if (response.success && response.data?.imageUrl != null) {
        imageUrl.value = response.data!.imageUrl!;
        hasImage.value = true;
        _saveImageMetadataToStorage();

        // Save horoscope data for future reference
        horoscopeData.value = response.data!.horoscopeDetails ?? {};

        // Parse and update Cung Mệnh & Cung Thân from API response
        await _safeUpdateCungMenhAndCungThan(response.data!.horoscopeDetails ?? {});

        // Download and cache image locally in background (only if cache is available)
        if (cacheAvailable.value) {
          _safeDownloadAndCacheImage(response.data!.imageUrl!);
        }
      } else {
        throw Exception(response.message ?? 'API returned no image URL');
      }
    } catch (e) {
      final errorMsg = _getUserFriendlyErrorMessage(e);
      imageError.value = errorMsg;
      rethrow; // Re-throw for retry logic
    } finally {
      isGeneratingImage.value = false;
      retryCount.value = 0; // Reset retry count on completion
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

    // Try simple API call without cache
    _generateHoroscopeImage().catchError((e) {
      imageError.value = 'Chế độ cơ bản - vui lòng thử lại sau';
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
      final apiService = HoroscopeApiService();
      final input = HoroscopeInput(
        hoTen: name.value,
        gioiTinh: gender.value,
        namXem: viewYear.value,
        dlNgay: birthDate.value!.day,
        dlThang: birthDate.value!.month,
        dlNam: birthDate.value!.year,
        dlGio: HoroscopeApiService.getHourFromString(birthHour.value),
        dlPhut: HoroscopeApiService.getMinuteFromString(birthHour.value),
        location: HoroscopeApiService.getLocation(birthDate.value!.year),
      );

      final response = await apiService.createHoroscope(input).timeout(const Duration(seconds: 30));

      if (response.success && response.data?.imageUrl != null) {
        imageUrl.value = response.data!.imageUrl!;
        hasImage.value = true;
        horoscopeData.value = response.data!.horoscopeDetails ?? {};
        await _updateCungMenhAndCungThanFromApiResponse(response.data!.horoscopeDetails ?? {});

        // Best-effort cache save; ignore errors
        _downloadAndCacheImage(response.data!.imageUrl!);
      } else {
        imageError.value = response.message ?? 'Không thể tạo lá số';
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
    final errorMsg = _getUserFriendlyErrorMessage(error);
    imageError.value = errorMsg;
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

  /// Get user-friendly error message
  String _getUserFriendlyErrorMessage(dynamic error) {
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

    if (!hasImage.value) {
      Get.snackbar(
        'Thông báo',
        'Chưa có ảnh lá số để tải',
        backgroundColor: Colors.orange,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
      return;
    }

    isDownloading.value = true;

    try {
      debugPrint('🚀 Starting download process...');

      // Give UI time to show "Đang tải..." state
      await Future.delayed(const Duration(milliseconds: 100));

      final imageBytes = await _getImageBytesForDownload();

      if (imageBytes != null && imageBytes.isNotEmpty) {
        await _saveImageToGallery(imageBytes);

        // Record download time and start cooldown
        _lastDownloadTime = DateTime.now();
        _startCooldownTimer();

        // Show success message
        _showDownloadSuccessMessage();
      } else {
        throw Exception('Không có dữ liệu ảnh');
      }
    } catch (e) {
      rethrow; // Re-throw for safe handler
    } finally {
      isDownloading.value = false;
    }
  }

  /// Get image bytes for download with fallback mechanisms
  Future<Uint8List?> _getImageBytesForDownload() async {
    Uint8List? imageBytes;

    // Strategy 1: Try local cache first (if cache is available)
    if (cacheAvailable.value && localImagePath.value.isNotEmpty) {
      imageBytes = await _getImageFromLocalCache();
    }

    // Strategy 2: Download from URL if no local cache
    if (imageBytes == null && imageUrl.value.isNotEmpty) {
      imageBytes = await _downloadImageFromUrl(imageUrl.value);
    }

    return imageBytes;
  }

  /// Get image from local cache with error handling
  Future<Uint8List?> _getImageFromLocalCache() async {
    try {
      final localFile = _safeResolveToFile(localImagePath.value);
      if (localFile != null && await localFile.exists()) {
        final bytes = await localFile.readAsBytes();
        debugPrint('✅ [DOWNLOAD] Loaded ${(bytes.length / 1024).toStringAsFixed(2)} KB from cache');
        return bytes;
      }
    } catch (e) {
      debugPrint('⚠️ [DOWNLOAD] Could not access local cache: $e');
      // Continue with network download
    }
    return null;
  }

  /// Safe wrapper for HoroscopeImagePathResolver.resolveToFile
  File? _safeResolveToFile(String path) {
    try {
      return HoroscopeImagePathResolver.resolveToFile(path);
    } catch (e) {
      debugPrint('⚠️ [RESOLVE] Could not resolve file path: $e');
      return null;
    }
  }

  /// Download image from URL for download action
  Future<Uint8List?> _downloadImageFromUrl(String url) async {
    debugPrint('📥 [DOWNLOAD] Downloading from network: $url');

    final dio = Dio();
    try {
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
        if (bytes.isNotEmpty) {
          debugPrint('🔽 [DOWNLOAD] Downloaded ${(bytes.length / 1024).toStringAsFixed(2)} KB');
          return bytes;
        }
      }

      throw Exception('Invalid response: ${response.statusCode}');
    } on DioException catch (e) {
      throw Exception('Network error: ${e.message}');
    } on TimeoutException catch (e) {
      throw Exception('Download timeout: ${e.message}');
    } finally {
      dio.close(force: true);
    }
  }

  /// Save image to gallery (placeholder for now)
  Future<void> _saveImageToGallery(Uint8List imageBytes) async {
    // Generate filename
    final cleanName = name.value.replaceAll(RegExp(r'[^\w\s-]'), '').replaceAll(RegExp(r'\s+'), '_');
    final fileName = 'horoscope_${cleanName}_${DateTime.now().millisecondsSinceEpoch}.png';

    debugPrint('💾 [GALLERY] Would save to gallery: $fileName (${(imageBytes.length / 1024).toStringAsFixed(2)} KB)');

    // TODO: Implement actual gallery save when packages are available
    // await Gal.putImageBytes(imageBytes, album: 'TuViVietNam', name: fileName);

    // For now, simulate save delay
    await Future.delayed(const Duration(milliseconds: 500));
  }

  /// Show download success message
  void _showDownloadSuccessMessage() {
    Get.snackbar(
      'Thành công',
      'Đã tải lá số thành công',
      backgroundColor: Colors.green,
      colorText: Colors.white,
      icon: const Icon(Icons.check_circle, color: Colors.white),
      snackPosition: SnackPosition.TOP,
      duration: const Duration(seconds: 2),
    );
  }

  /// Handle download failure gracefully
  void _handleDownloadFailure(dynamic error) {
    final errorMessage = _getDownloadErrorMessage(error);

    debugPrint('❌ [DOWNLOAD FAIL] $errorMessage');

    Get.snackbar(
      'Lỗi tải xuống',
      errorMessage,
      backgroundColor: Colors.red,
      colorText: Colors.white,
      snackPosition: SnackPosition.TOP,
      duration: const Duration(seconds: 3),
    );

    // Reset download state
    isDownloading.value = false;
  }

  /// Get specific error message for download failures
  String _getDownloadErrorMessage(dynamic error) {
    final errorString = error.toString().toLowerCase();

    if (errorString.contains('permission') || errorString.contains('access')) {
      return 'Không có quyền truy cập thư viện ảnh. Vui lòng cấp quyền trong Cài đặt.';
    } else if (errorString.contains('space') || errorString.contains('storage')) {
      return 'Không đủ dung lượng để lưu ảnh. Vui lòng giải phóng bộ nhớ.';
    } else if (errorString.contains('network') || errorString.contains('connection')) {
      return 'Lỗi kết nối mạng. Vui lòng kiểm tra internet và thử lại.';
    } else if (errorString.contains('timeout')) {
      return 'Hết thời gian chờ tải xuống. Vui lòng thử lại.';
    } else {
      return 'Không thể tải lá số. Vui lòng thử lại sau.';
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
  void navigateToInterpretation() {
    final args = Get.arguments;

    // Pass the original source if coming from horoscope_create, otherwise use horoscope_detail
    final navigationSource = source.value == 'horoscope_create' ? 'horoscope_create' : 'horoscope_detail';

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

      // Create API input
      final input = HoroscopeInput(
        hoTen: name.value,
        gioiTinh: gender.value,
        namXem: viewYear.value,
        dlNgay: birthDate.value!.day,
        dlThang: birthDate.value!.month,
        dlNam: birthDate.value!.year,
        dlGio: HoroscopeApiService.getHourFromString(birthHour.value),
        dlPhut: HoroscopeApiService.getMinuteFromString(birthHour.value),
        location: HoroscopeApiService.getLocation(birthDate.value!.year),
      );

      // Call API
      final apiService = HoroscopeApiService();
      final response = await apiService.createHoroscope(input);

      // Close loading dialog
      Get.back();

      if (response.success && response.data?.imageUrl != null) {
        debugPrint('✅ [NEW IMAGE] Got fresh image URL: ${response.data!.imageUrl}');

        // Update image URL
        imageUrl.value = response.data!.imageUrl!;
        hasImage.value = true;

        // Update horoscope data
        horoscopeData.value = response.data!.horoscopeDetails ?? {};

        // ✅ Parse and update Cung Mệnh & Cung Thân from API response
        await _safeUpdateCungMenhAndCungThan(response.data!.horoscopeDetails ?? {});

        // Download and cache image locally in background (only if cache is available)
        if (cacheAvailable.value) {
          _safeDownloadAndCacheImage(response.data!.imageUrl!);
        }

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
        throw Exception('API returned no image URL');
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

  /// Cleanup and disposal
  @override
  void onClose() {
    _initializationTimeout?.cancel();
    super.onClose();
  }
}

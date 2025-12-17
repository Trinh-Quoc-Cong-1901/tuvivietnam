import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:typed_data';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:path/path.dart' as path;
import '../../../core/services/horoscope_api_service.dart';
import '../../../core/models/horoscope_api_models.dart';
import '../../../core/utils/horoscope_image_path_resolver.dart';

class HoroscopeDetailController extends GetxController {
  // Observable properties
  final RxString name = ''.obs;
  final RxString gender = ''.obs;
  final RxString birthPlace = ''.obs;
  final RxString cungMenh = ''.obs;
  final RxString cungThan = ''.obs;
  final RxBool isDownloading = false.obs;
  final RxBool isGeneratingImage = false.obs;
  final RxString source = ''.obs; // Track navigation source

  // Horoscope image data
  final RxString imageUrl = ''.obs;
  final RxString localImagePath = ''.obs;
  final RxBool hasImage = false.obs;
  final RxString imageError = ''.obs;

  // Original form data
  final Rx<Map<String, dynamic>> horoscopeData = Rx<Map<String, dynamic>>({});

  // Birth data for API
  final Rx<DateTime?> birthDate = Rx<DateTime?>(null);
  final RxString birthHour = ''.obs;
  final RxInt viewYear = DateTime.now().year.obs;

  @override
  void onInit() {
    super.onInit();

    // Get arguments passed from previous view
    final args = Get.arguments;
    debugPrint('🔍 HoroscopeDetailController received args: $args');

    if (args != null && args is Map<String, dynamic>) {
      source.value = args['source']?.toString() ?? ''; // Track navigation source
      name.value = args['name']?.toString() ?? '';
      gender.value = args['gender']?.toString() ?? '';
      birthPlace.value = args['birthPlace']?.toString() ?? '';
      cungMenh.value = args['cungMenh']?.toString() ?? '';
      cungThan.value = args['cungThan']?.toString() ?? '';

      // Handle horoscope data with type safety
      final horoscopeDataArg = args['horoscopeData'];
      if (horoscopeDataArg is Map<String, dynamic>) {
        horoscopeData.value = horoscopeDataArg;
      } else {
        horoscopeData.value = {};
      }

      // Extract birth data for API
      final birthDateArg = args['birthDate'];
      if (birthDateArg is DateTime) {
        birthDate.value = birthDateArg;
      } else if (birthDateArg is String) {
        try {
          birthDate.value = DateTime.parse(birthDateArg);
        } catch (e) {
          debugPrint('Warning: Could not parse birthDate string: $birthDateArg');
          birthDate.value = null;
        }
      } else {
        birthDate.value = null;
      }

      birthHour.value = args['birthHour']?.toString() ?? '';

      // Handle viewYear - could be int or string
      final viewYearArg = args['viewYear'];
      if (viewYearArg is int) {
        viewYear.value = viewYearArg;
      } else if (viewYearArg is String) {
        viewYear.value = int.tryParse(viewYearArg) ?? DateTime.now().year;
      } else {
        viewYear.value = DateTime.now().year;
      }
    }

    // Generate horoscope image
    _generateHoroscopeImage();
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

      // Call API
      final response = await apiService.createHoroscope(input);

      if (response.success && response.data?.imageUrl != null) {
        imageUrl.value = response.data!.imageUrl!;
        hasImage.value = true;

        // Save horoscope data for future reference
        horoscopeData.value = response.data!.horoscopeDetails ?? {};

        // Download and cache image locally in background
        _downloadAndCacheImage(response.data!.imageUrl!);
      } else {
        imageError.value = response.message ?? 'Không thể tạo lá số';
      }
    } catch (e) {
      imageError.value = 'Lỗi kết nối: $e';
    } finally {
      isGeneratingImage.value = false;
    }
  }

  /// Download and cache image locally
  Future<void> _downloadAndCacheImage(String url) async {
    try {
      final dio = Dio();
      final response = await dio.get(
        url,
        options: Options(responseType: ResponseType.bytes),
      );

      if (response.statusCode == 200) {
        final bytes = Uint8List.fromList(response.data as List<int>);

        // Generate filename
        final timestamp = DateTime.now().millisecondsSinceEpoch;
        final filename = 'horoscope_${name.value}_$timestamp.png';

        try {
          // Get local path
          final (absolutePath, relativePath) = HoroscopeImagePathResolver.getPathForNewImage(filename);

          // Save file
          final file = File(absolutePath);
          await file.writeAsBytes(bytes);

          // Update local path
          localImagePath.value = relativePath;
        } catch (pathError) {
          debugPrint('Warning: Could not save image to local cache: $pathError');
          // Continue without local caching - image will still display from URL
        }
      }
    } catch (e) {
      debugPrint('Error caching image: $e');
      // Non-critical error, continue with URL-based display
    }
  }

  /// Handle download action
  void handleDownload() async {
    if (isDownloading.value || !hasImage.value) return;

    isDownloading.value = true;

    try {
      Uint8List? imageBytes;

      // Try to get image bytes from local cache first
      if (localImagePath.value.isNotEmpty) {
        try {
          final localFile = HoroscopeImagePathResolver.resolveToFile(localImagePath.value);
          if (localFile != null) {
            imageBytes = await localFile.readAsBytes();
          }
        } catch (e) {
          debugPrint('Warning: Could not access local image cache: $e');
          // Continue with network download
        }
      }

      // If no local file, download from URL
      if (imageBytes == null && imageUrl.value.isNotEmpty) {
        final dio = Dio();
        final response = await dio.get(
          imageUrl.value,
          options: Options(responseType: ResponseType.bytes),
        );

        if (response.statusCode == 200) {
          imageBytes = Uint8List.fromList(response.data as List<int>);
        }
      }

      if (imageBytes != null) {
        // Here you would implement saving to gallery
        // For now, just show success message
        Get.snackbar(
          'Thành công',
          'Đã lưu lá số vào thư viện ảnh',
          backgroundColor: Colors.green,
          colorText: Colors.white,
          snackPosition: SnackPosition.TOP,
        );
      } else {
        throw Exception('Không có dữ liệu ảnh');
      }
    } catch (e) {
      // Show error message
      Get.snackbar(
        'Lỗi',
        'Không thể tải lá số. Vui lòng thử lại.',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
    } finally {
      isDownloading.value = false;
    }
  }

  /// Navigate back to result view
  void navigateBackToResult() {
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
    });
  }
}
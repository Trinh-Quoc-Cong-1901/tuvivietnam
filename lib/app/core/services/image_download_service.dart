import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:device_info_plus/device_info_plus.dart';

class ImageDownloadService {
  static final Dio _dio = Dio();
  static const MethodChannel _imageSaverChannel =
      MethodChannel('tu_vi_dau_so/image_saver');

  /// Download horoscope image and save to external accessible storage
  static Future<Map<String, dynamic>> downloadHoroscopeImage({
    required String imageUrl,
    String? localImagePath,
    required String name,
    DateTime? birthDate,
    String? birthHour,
  }) async {
    try {
      debugPrint('🚀 Starting horoscope image download...');

      Uint8List? imageBytes;

      // ✅ LAYER 1: Try local file first if available
      if (localImagePath != null && localImagePath.isNotEmpty) {
        try {
          final localFile = File(localImagePath);
          if (await localFile.exists()) {
            debugPrint('⚡ Using local cached image: $localImagePath');
            imageBytes = await localFile.readAsBytes();
            debugPrint('✅ Loaded ${(imageBytes.length / 1024).toStringAsFixed(2)} KB from local cache');
          }
        } catch (e) {
          debugPrint('⚠️ Failed to read local image: $e');
        }
      }

      // ✅ LAYER 2: Download from network if no local file
      if (imageBytes == null) {
        debugPrint('📥 Downloading from network: $imageUrl');

        final response = await _dio.get(
          imageUrl,
          options: Options(
            responseType: ResponseType.bytes,
            sendTimeout: const Duration(seconds: 30),
            receiveTimeout: const Duration(seconds: 60),
          ),
        );

        if (response.statusCode == 200) {
          imageBytes = Uint8List.fromList(response.data as List<int>);
          debugPrint('🔽 Downloaded ${(imageBytes.length / 1024).toStringAsFixed(2)} KB');
        } else {
          throw Exception('HTTP ${response.statusCode}: Failed to download image');
        }
      }

      // Ensure imageBytes is not null after download attempts
      if (imageBytes == null || imageBytes.isEmpty) {
        throw Exception('No image data available after download attempts');
      }

      // ✅ LAYER 3: Save to gallery / external storage
      final savedPath = await _saveToExternalStorage(
        imageBytes,
        name: name,
        birthDate: birthDate,
        birthHour: birthHour,
      );

      return {
        'success': true,
        'message': 'Lá số đã được lưu thành công!',
        'savedPath': savedPath,
        'detailMessage': _getSuccessDetailMessage(savedPath),
      };

    } catch (e) {
      debugPrint('❌ Error downloading horoscope image: $e');
      return {
        'success': false,
        'message': 'Không thể tải lá số. Vui lòng thử lại.',
        'error': e.toString(),
      };
    }
  }

  /// Save image bytes to platform-specific external storage
  static Future<String> _saveToExternalStorage(
    Uint8List imageBytes, {
    required String name,
    DateTime? birthDate,
    String? birthHour,
  }) async {
    // Generate filename with user info and timestamp
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final cleanName = name.replaceAll(RegExp(r'[^\w\s-]'), '').trim();
    final dateStr = birthDate != null
        ? '_${birthDate.day.toString().padLeft(2, '0')}${birthDate.month.toString().padLeft(2, '0')}${birthDate.year}'
        : '';

    final filename = 'TuVi_$cleanName${dateStr}_$timestamp.png';

    if (Platform.isAndroid) {
      await _requestAndroidPermission();
      final saved = await _saveWithMethodChannel(imageBytes, filename);
      if (saved) {
        return 'gallery';
      }
      debugPrint('⚠️ Fallback to app storage on Android');
      final Directory? externalDir = await getExternalStorageDirectory();
      if (externalDir == null) {
        throw Exception('Cannot access external storage on Android');
      }
      final tuViDir = Directory('${externalDir.path}/TuViDauSo');
      if (!await tuViDir.exists()) {
        await tuViDir.create(recursive: true);
      }
      final file = File('${tuViDir.path}/$filename');
      await file.writeAsBytes(imageBytes);
      return file.path;

    } else if (Platform.isIOS) {
      final saved = await _saveWithMethodChannel(imageBytes, filename);
      if (saved) {
        return 'photo_library';
      }
      debugPrint('⚠️ Fallback to app documents on iOS');
      final Directory documentsDir = await getApplicationDocumentsDirectory();
      final tuViDir = Directory('${documentsDir.path}/TuViDauSo');
      if (!await tuViDir.exists()) {
        await tuViDir.create(recursive: true);
      }
      final file = File('${tuViDir.path}/$filename');
      await file.writeAsBytes(imageBytes);
      return file.path;

    } else {
      // ✅ Other platforms: Use Documents directory as fallback
      final Directory documentsDir = await getApplicationDocumentsDirectory();
      final file = File('${documentsDir.path}/$filename');
      await file.writeAsBytes(imageBytes);

      debugPrint('✅ Saved to Documents: ${file.path}');
      return file.path;
    }
  }

  /// Get detailed success message with file location info
  static String _getSuccessDetailMessage(String savedPath) {
    if (Platform.isAndroid) {
      return 'Lá số đã được lưu thành công!';
    } else if (Platform.isIOS) {
      return 'Lá số đã được lưu thành công!';
    } else {
      return 'Lá số đã được lưu thành công!';
    }
  }

  static Future<void> _requestAndroidPermission() async {
    try {
      int sdkInt = 0;
      try {
        final deviceInfo = await DeviceInfoPlugin().androidInfo;
        sdkInt = deviceInfo.version.sdkInt;
      } catch (e) {
        debugPrint('⚠️ Device info unavailable, assume Android 13+: $e');
        sdkInt = 33;
      }

      if (sdkInt >= 33) {
        final status = await Permission.photos.request();
        if (!status.isGranted) {
          throw Exception('Photo permission denied');
        }
      } else {
        final status = await Permission.storage.request();
        if (!status.isGranted) {
          throw Exception('Storage permission denied');
        }
      }
    } on MissingPluginException catch (e) {
      // Fallback: proceed without runtime permission if plugin isn't registered
      debugPrint('⚠️ Permission plugin unavailable, skipping request: $e');
    } catch (e) {
      debugPrint('⚠️ Permission request failed: $e');
      rethrow;
    }
  }

  static Future<bool> _saveWithMethodChannel(
    Uint8List bytes,
    String fileName,
  ) async {
    try {
      final success = await _imageSaverChannel.invokeMethod<bool>(
        'saveImage',
        {
          'bytes': bytes,
          'name': fileName,
        },
      );
      return success == true;
    } catch (e) {
      debugPrint('❌ MethodChannel save failed: $e');
      return false;
    }
  }

  /// Show success dialog with custom styling
  static void showSuccessDialog({
    required String title,
    required String message,
    String? detailMessage,
  }) {
    Get.dialog(
      Dialog(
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
              // Success icon with gradient
              Container(
                width: 64,
                height: 64,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xFF4CAF50), // Green
                      Color(0xFF45A049), // Dark green
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check,
                  color: Colors.white,
                  size: 32,
                ),
              ),
              const SizedBox(height: 20),
              // Title
              Text(
                title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1A1A1A),
                  fontFamily: 'SVN-Gilroy',
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              // Message
              Text(
                detailMessage ?? message,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF666666),
                  fontFamily: 'SVN-Gilroy',
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              // OK Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Get.back(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6BA0F4),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 2,
                  ),
                  child: const Text(
                    'OK',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'SVN-Gilroy',
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: true,
    );
  }

  /// Show error dialog
  static void showErrorDialog({
    required String title,
    required String message,
  }) {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Error icon
              Container(
                width: 64,
                height: 64,
                decoration: const BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.error_outline,
                  color: Colors.white,
                  size: 32,
                ),
              ),
              const SizedBox(height: 20),
              // Title
              Text(
                title,
                style: const TextStyle(
                  fontSize: 20,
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
              const SizedBox(height: 24),
              // OK Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Get.back(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 2,
                  ),
                  child: const Text(
                    'OK',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'SVN-Gilroy',
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: true,
    );
  }
}

import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';
import 'package:dio/dio.dart';

/// Reusable widget for sharing horoscope images
/// Can be used in multiple screens like horoscope_detail, compatibility_result, etc.
class HoroscopeShareButton extends StatelessWidget {
  final String? localImagePath;
  final String? imageUrl;
  final String title;
  final String? subtitle;
  final String? birthDate;
  final String? birthHour;
  final String appMessage;
  final Color? iconColor;
  final double? iconSize;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTapCallback;

  const HoroscopeShareButton({
    super.key,
    this.localImagePath,
    this.imageUrl,
    required this.title,
    this.subtitle,
    this.birthDate,
    this.birthHour,
    this.appMessage = 'Từ ứng dụng Tử Vi Việt Nam',
    this.iconColor = Colors.white,
    this.iconSize,
    this.padding,
    this.onTapCallback,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        onTapCallback?.call();
        _handleShareTap();
      },
      child: Padding(
        padding: padding ?? EdgeInsets.all(6.w),
        child: Image.asset(
          'assets/icons/share.png',
          width: iconSize ?? 29.w,
          color: iconColor,
        ),
      ),
    );
  }

  /// Handle share button tap with image resolution
  Future<void> _handleShareTap() async {
    try {
      debugPrint('📤 [SHARE] Starting share process...');

      // Prepare share message
      String message = title;

      if (subtitle != null && subtitle!.isNotEmpty) {
        message += ' - $subtitle';
      }

      // Add birth info if available
      if (birthDate != null && birthDate!.isNotEmpty) {
        message += '\nNgày sinh: $birthDate';
      }

      if (birthHour != null && birthHour!.isNotEmpty) {
        message += ' - $birthHour';
      }

      message += '\n$appMessage';

      Uint8List? imageBytes;

      // Try local file first if available
      if (localImagePath != null && localImagePath!.isNotEmpty) {
        try {
          final localFile = File(localImagePath!);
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
        if (imageUrl == null || imageUrl!.isEmpty) {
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

        // Show loading dialog
        _showLoadingDialog();

        try {
          debugPrint('📥 [SHARE] Downloading from network: $imageUrl');
          final dio = Dio();
          final response = await dio.get(
            imageUrl!,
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
      final fileName = 'horoscope_${DateTime.now().millisecondsSinceEpoch}.png';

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
          subject: title,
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
        'Không thể chia sẻ lá số. Vui lòng thử lại.',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        icon: const Icon(Icons.error_outline, color: Colors.white),
        duration: const Duration(seconds: 2),
      );
    }
  }

  /// Show loading dialog while downloading image
  void _showLoadingDialog() {
    Get.dialog(
      PopScope(
        canPop: false,
        child: Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.r),
          ),
          child: Container(
            padding: EdgeInsets.all(24.w),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFFF8F9FF),
                  Color(0xFFFFFFFF),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              borderRadius: BorderRadius.circular(20.r),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 64.w,
                  height: 64.w,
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
                  child: Padding(
                    padding: EdgeInsets.all(16.w),
                    child: const CircularProgressIndicator(
                      strokeWidth: 3,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  ),
                ),
                SizedBox(height: 20.h),
                Text(
                  'Đang tải ảnh',
                  style: TextStyle(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF1A1A1A),
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 12.h),
                Text(
                  'Vui lòng đợi trong giây lát...',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF666666),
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
  }
}
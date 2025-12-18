import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../models/horoscope_api_models.dart';
import 'horoscope_image_widget.dart';

/// A reusable dialog widget for displaying zoomable horoscope images
///
/// This widget provides:
/// - Interactive zoom/pan functionality (0.5x to 5.0x)
/// - Tap outside to dismiss
/// - Close button overlay
/// - Instructions text at bottom
/// - Error handling for image loading
class ZoomableHoroscopeDialog extends StatelessWidget {
  /// Local image path (optional)
  final String? localImagePath;

  /// Cached image URL (optional)
  final String? cachedImageUrl;

  /// Horoscope item data
  final HoroscopeItem horoscopeItem;

  /// Custom error widget builder (optional)
  final Widget Function(BuildContext context)? errorWidget;

  const ZoomableHoroscopeDialog({
    super.key,
    this.localImagePath,
    this.cachedImageUrl,
    required this.horoscopeItem,
    this.errorWidget,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.zero,
      child: Stack(
        children: [
          // Dismissible area - tap outside to close
          GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: Container(
              width: double.infinity,
              height: double.infinity,
              color: Colors.transparent,
            ),
          ),

          // Zoomable image
          Center(
            child: Container(
              padding: EdgeInsets.all(5.w),
              child: InteractiveViewer(
                minScale: 0.5,
                maxScale: 5.0,
                child: HoroscopeImageWidget(
                  localImagePath: localImagePath,
                  cachedImageUrl: cachedImageUrl,
                  horoscopeItem: horoscopeItem,
                  fit: BoxFit.contain,
                  errorWidget: errorWidget ?? _buildDefaultErrorWidget,
                ),
              ),
            ),
          ),

          // Close button
          Positioned(
            top: 50.h,
            right: 20.w,
            child: GestureDetector(
              onTap: () => Navigator.of(context).pop(),
              child: Container(
                width: 40.w,
                height: 40.w,
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Icon(
                  Icons.close,
                  color: Colors.white,
                  size: 24.sp,
                ),
              ),
            ),
          ),

          // Instructions text
          Positioned(
            bottom: 80.h,
            left: 0,
            right: 0,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
              child: Text(
                'Chạm và kéo để phóng to/thu nhỏ • Chạm ngoài để thoát',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.8),
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Default error widget when image fails to load
  Widget _buildDefaultErrorWidget(BuildContext context) {
    return Container(
      color: Colors.black26,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              color: Colors.white,
              size: 48.sp,
            ),
            SizedBox(height: 16.h),
            Text(
              'Không thể hiển thị ảnh',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16.sp,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Static method to show the dialog
  ///
  /// Usage:
  /// ```dart
  /// ZoomableHoroscopeDialog.show(
  ///   context: context,
  ///   localImagePath: localPath,
  ///   cachedImageUrl: imageUrl,
  ///   horoscopeItem: item,
  /// );
  /// ```
  static void show({
    required BuildContext context,
    String? localImagePath,
    String? cachedImageUrl,
    required HoroscopeItem horoscopeItem,
    Widget Function(BuildContext context)? errorWidget,
  }) {
    showDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black87,
      builder: (context) => ZoomableHoroscopeDialog(
        localImagePath: localImagePath,
        cachedImageUrl: cachedImageUrl,
        horoscopeItem: horoscopeItem,
        errorWidget: errorWidget,
      ),
    );
  }
}
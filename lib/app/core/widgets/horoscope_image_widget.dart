import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:dio/dio.dart';
import '../models/horoscope_api_models.dart';
import '../utils/horoscope_image_path_resolver.dart';
import '../constants/app_colors.dart';
import '../services/horoscope_api_service.dart';

/// LasoImage widget - displays horoscope chart images with 3-layer fallback system
/// Similar to lich-am app implementation
class HoroscopeImageWidget extends StatefulWidget {
  final String? localImagePath;
  final String? cachedImageUrl;
  final HoroscopeItem? horoscopeItem;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Widget Function(BuildContext context)? errorWidget;

  const HoroscopeImageWidget({
    super.key,
    this.localImagePath,
    this.cachedImageUrl,
    this.horoscopeItem,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.errorWidget,
  });

  @override
  State<HoroscopeImageWidget> createState() => _HoroscopeImageWidgetState();
}

class _HoroscopeImageWidgetState extends State<HoroscopeImageWidget> {
  bool _isLoading = false;
  bool _isRegenerating = false;
  String? _error;
  Uint8List? _imageBytes;

  @override
  void initState() {
    super.initState();
    _loadImage();
  }

  @override
  void didUpdateWidget(HoroscopeImageWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Reload image if paths changed
    if (oldWidget.localImagePath != widget.localImagePath ||
        oldWidget.cachedImageUrl != widget.cachedImageUrl) {
      _loadImage();
    }
  }

  /// Load image with 3-layer fallback: local → cached URL → API re-call
  /// Implementation similar to lich-am app
  Future<void> _loadImage() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
        _error = null;
        _imageBytes = null;
        _isRegenerating = false;
      });
    }

    debugPrint('🖼️ [HOROSCOPE_IMAGE] Starting image load process...');

    try {
      // ✅ LAYER 1: Try local file first (instant)
      if (widget.localImagePath != null && widget.localImagePath!.isNotEmpty) {
        debugPrint('⚡ [LAYER 1] Trying local file: ${widget.localImagePath}');
        final localFile = HoroscopeImagePathResolver.resolveToFile(widget.localImagePath);
        if (localFile != null) {
          final bytes = await localFile.readAsBytes();
          debugPrint('✅ [LAYER 1] Loaded ${(bytes.length / 1024).toStringAsFixed(2)} KB from cache');
          if (mounted) {
            setState(() {
              _imageBytes = bytes;
              _isLoading = false;
            });
          }
          return;
        } else {
          debugPrint('⚠️ [LAYER 1] Local file not found after resolving');
        }
      } else {
        debugPrint('⚠️ [LAYER 1] No localImagePath available');
      }

      // ✅ LAYER 2: Try cached URL (network download)
      if (widget.cachedImageUrl != null && widget.cachedImageUrl!.isNotEmpty) {
        debugPrint('📥 [LAYER 2] Downloading from network: ${widget.cachedImageUrl}');
        final dio = Dio();
        final response = await dio.get(
          widget.cachedImageUrl!,
          options: Options(responseType: ResponseType.bytes),
        );

        if (response.statusCode == 200 && response.data != null) {
          final bytes = Uint8List.fromList(response.data as List<int>);
          debugPrint('✅ [LAYER 2] Downloaded ${(bytes.length / 1024).toStringAsFixed(2)} KB');
          if (mounted) {
            setState(() {
              _imageBytes = bytes;
              _isLoading = false;
            });
          }
          return;
        } else {
          debugPrint('❌ [LAYER 2] Download failed: HTTP ${response.statusCode}');
        }
      } else {
        debugPrint('⚠️ [LAYER 2] No cachedImageUrl available');
      }

      // ✅ LAYER 3: API re-call if horoscope item available
      if (widget.horoscopeItem != null) {
        debugPrint('🔄 [LAYER 3] Attempting API re-call...');
        await _regenerateFromAPI();
        return;
      }

      // If we get here, all layers failed
      debugPrint('❌ [ALL LAYERS FAILED] No more fallback options');
      if (mounted) {
        setState(() {
          _error = 'Không thể tải ảnh lá số';
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('❌ [LOAD_IMAGE] Error: $e');
      if (mounted) {
        setState(() {
          _error = 'Lỗi tải ảnh: $e';
          _isLoading = false;
        });
      }
    }
  }

  /// Layer 3: Regenerate image from API using horoscope item data
  Future<void> _regenerateFromAPI() async {
    if (widget.horoscopeItem == null) return;

    if (mounted) {
      setState(() {
        _isRegenerating = true;
      });
    }

    try {
      final item = widget.horoscopeItem!;
      debugPrint('🔄 [API_REGEN] Regenerating for: ${item.hoTen}');

      // Create API input from horoscope item
      final input = HoroscopeInput(
        hoTen: item.hoTen,
        gioiTinh: item.gioiTinh,
        namXem: item.namXem,
        dlNgay: item.ngaySinh?.day ?? 1,
        dlThang: item.ngaySinh?.month ?? 1,
        dlNam: item.ngaySinh?.year ?? DateTime.now().year,
        dlGio: HoroscopeApiService.getHourFromString(item.gioSinh),
        dlPhut: HoroscopeApiService.getMinuteFromString(item.gioSinh),
        location: HoroscopeApiService.getLocation(item.ngaySinh?.year ?? DateTime.now().year),
      );

      final apiService = HoroscopeApiService();
      final response = await apiService.createHoroscope(input);

      if (response.success && response.data?.imageUrl != null) {
        debugPrint('✅ [API_REGEN] New image URL: ${response.data!.imageUrl}');

        // Download new image
        final dio = Dio();
        final downloadResponse = await dio.get(
          response.data!.imageUrl!,
          options: Options(responseType: ResponseType.bytes),
        );

        if (downloadResponse.statusCode == 200) {
          final bytes = Uint8List.fromList(downloadResponse.data as List<int>);
          debugPrint('✅ [API_REGEN] Downloaded ${(bytes.length / 1024).toStringAsFixed(2)} KB');

          if (mounted) {
            setState(() {
              _imageBytes = bytes;
              _isLoading = false;
              _isRegenerating = false;
            });
          }
          return;
        }
      }

      throw Exception('API regeneration failed: ${response.message}');
    } catch (e) {
      debugPrint('❌ [API_REGEN] Error: $e');
      if (mounted) {
        setState(() {
          _error = 'Không thể tạo lại ảnh lá số';
          _isLoading = false;
          _isRegenerating = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading || _isRegenerating) {
      return _buildLoadingWidget();
    }

    if (_error != null) {
      return widget.errorWidget?.call(context) ?? _buildErrorWidget();
    }

    if (_imageBytes != null) {
      return Image.memory(
        _imageBytes!,
        width: widget.width,
        height: widget.height,
        fit: widget.fit,
      );
    }

    return _buildPlaceholderWidget();
  }

  Widget _buildLoadingWidget() {
    return Container(
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Gradient circle with loading indicator (similar to lich-am)
            Container(
              width: 64.w,
              height: 64.w,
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
              ),
              child: Padding(
                padding: EdgeInsets.all(16.w),
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
            ),
            SizedBox(height: 20.h),
            Text(
              _isRegenerating ? 'Đang tạo lại lá số...' : 'Đang tạo lá số...',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 8.h),
            Text(
              'Vui lòng đợi trong giây lát...',
              style: TextStyle(
                fontSize: 14.sp,
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorWidget() {
    return Container(
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(
          color: Colors.grey[300]!,
          width: 1,
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 64.w,
              height: 64.w,
              decoration: BoxDecoration(
                color: Colors.red[50],
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.error_outline,
                color: Colors.red[400],
                size: 32.sp,
              ),
            ),
            SizedBox(height: 16.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Text(
                _error ?? 'Không thể hiển thị ảnh',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w500,
                  color: Colors.red[700],
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            SizedBox(height: 16.h),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: TextButton(
                onPressed: _loadImage,
                style: TextButton.styleFrom(
                  minimumSize: Size.zero,
                  padding: EdgeInsets.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  'Thử lại',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholderWidget() {
    return Container(
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80.w,
              height: 80.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [
                    AppColors.primary.withValues(alpha: 0.1),
                    AppColors.primary.withValues(alpha: 0.05),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Icon(
                Icons.auto_awesome,
                size: 40.sp,
                color: AppColors.primary,
              ),
            ),
            SizedBox(height: 16.h),
            Text(
              'Lá số tử vi',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: 4.h),
            Text(
              'Đang chuẩn bị...',
              style: TextStyle(
                fontSize: 14.sp,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

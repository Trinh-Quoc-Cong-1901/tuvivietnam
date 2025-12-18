import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';
import '../models/horoscope_api_models.dart';
import '../utils/horoscope_image_path_resolver.dart';

/// Simple horoscope image widget with local-first cache and single network load.
/// Avoids recursive API calls to prevent ANRs.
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
  int? get _cacheWidth {
    if (widget.width == null) return null;
    // Downscale decoding to avoid OOM/ANR when server returns very large images.
    final dpr = MediaQuery.maybeOf(context)?.devicePixelRatio ?? 2.0;
    return (widget.width! * dpr).clamp(400, 2000).toInt();
  }

  int? get _cacheHeight {
    if (widget.height == null) return null;
    final dpr = MediaQuery.maybeOf(context)?.devicePixelRatio ?? 2.0;
    return (widget.height! * dpr).clamp(400, 2000).toInt();
  }

  /// Load image with 3-layer fallback similar to lich-am LasoImage
  @override
  Widget build(BuildContext context) {
    // ✅ LAYER 1: Try local file first (instant)
    if (widget.localImagePath != null && widget.localImagePath!.isNotEmpty) {
      final localFile = HoroscopeImagePathResolver.resolveToFile(widget.localImagePath);
      if (localFile != null) {
        debugPrint('✅ [LAYER 1] Using local file: ${localFile.path}');
        return Image.file(
          localFile,
          width: widget.width,
          height: widget.height,
          fit: widget.fit,
          cacheWidth: _cacheWidth,
          cacheHeight: _cacheHeight,
          filterQuality: FilterQuality.low,
          errorBuilder: (context, error, stackTrace) {
            debugPrint('⚠️ [LAYER 1] Local file load error: $error');
            return _buildNetworkFallback(context);
          },
        );
      } else {
        debugPrint('⚠️ [LAYER 1] Local file not found: ${widget.localImagePath}');
      }
    }

    return _buildNetworkFallback(context);
  }

  /// Build network fallback with cached network image
  Widget _buildNetworkFallback(BuildContext context) {
    if (widget.cachedImageUrl != null && widget.cachedImageUrl!.isNotEmpty) {
      debugPrint('🌐 [LAYER 2] Using cached network URL: ${widget.cachedImageUrl}');
      return CachedNetworkImage(
        imageUrl: widget.cachedImageUrl!,
        memCacheWidth: _cacheWidth,
        memCacheHeight: _cacheHeight,
        placeholder: (context, url) => _buildShimmerPlaceholder(),
        imageBuilder: (context, imageProvider) => Image(
          image: imageProvider,
          width: widget.width,
          height: widget.height,
          fit: widget.fit,
          filterQuality: FilterQuality.low,
        ),
        errorWidget: (context, url, error) {
          debugPrint('⚠️ [LAYER 2] Network fallback failed: $error');
          return _buildLoadingOrError(context);
        },
      );
    }

    // No cached URL - show loading placeholder
    return _buildLoadingOrError(context);
  }

  /// Show loading or error based on fetching state
  Widget _buildLoadingOrError(BuildContext context) {
    // Show loading placeholder instead of error initially
    // This prevents the "Cannot display image" message from showing immediately
    return _buildShimmerPlaceholder();
  }

  /// Build shimmer placeholder for loading state
  Widget _buildShimmerPlaceholder() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          color: Colors.grey[300],
          borderRadius: BorderRadius.circular(8.r),
        ),
      ),
    );
  }

  Widget _buildErrorWidget(BuildContext context, String message) {
    if (widget.errorWidget != null) {
      return widget.errorWidget!(context);
    }

    return Container(
      width: widget.width,
      height: widget.height,
      color: Colors.grey[200],
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            color: Colors.grey[400],
            size: 48.sp,
          ),
          SizedBox(height: 8.h),
          Text(
            message,
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 12.sp,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

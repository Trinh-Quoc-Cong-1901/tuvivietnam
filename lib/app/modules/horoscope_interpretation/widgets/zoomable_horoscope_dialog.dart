import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/widgets/horoscope_image_widget.dart';
import '../../../core/models/horoscope_api_models.dart';

/// Zoomable Horoscope Dialog similar to lich-am ZoomableImageDialog
class ZoomableHoroscopeDialog extends StatefulWidget {
  final String? localImagePath;
  final String? cachedImageUrl;
  final HoroscopeItem? horoscopeItem;

  const ZoomableHoroscopeDialog({
    super.key,
    this.localImagePath,
    this.cachedImageUrl,
    this.horoscopeItem,
  });

  /// Show dialog helper
  static void show(
    BuildContext context, {
    String? localImagePath,
    String? cachedImageUrl,
    HoroscopeItem? horoscopeItem,
  }) {
    showDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black87,
      builder: (context) => ZoomableHoroscopeDialog(
        localImagePath: localImagePath,
        cachedImageUrl: cachedImageUrl,
        horoscopeItem: horoscopeItem,
      ),
    );
  }

  @override
  State<ZoomableHoroscopeDialog> createState() => _ZoomableHoroscopeDialogState();
}

class _ZoomableHoroscopeDialogState extends State<ZoomableHoroscopeDialog>
    with SingleTickerProviderStateMixin {
  late TransformationController _transformationController;
  late AnimationController _animationController;
  Animation<Matrix4>? _animation;
  double _currentScale = 1.0;
  bool _showZoomIndicator = false;

  @override
  void initState() {
    super.initState();
    _transformationController = TransformationController();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _transformationController.addListener(_onTransformationChanged);
  }

  @override
  void dispose() {
    _transformationController.removeListener(_onTransformationChanged);
    _transformationController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _onTransformationChanged() {
    final scale = _transformationController.value.getMaxScaleOnAxis();
    if ((scale - _currentScale).abs() > 0.01) {
      setState(() {
        _currentScale = scale;
      });
    }
  }

  void _handleDoubleTap(TapDownDetails details) {
    final currentScale = _transformationController.value.getMaxScaleOnAxis();
    final targetScale = currentScale > 1.5 ? 1.0 : 2.0;

    setState(() {
      _showZoomIndicator = true;
    });

    Future.delayed(const Duration(milliseconds: 1000), () {
      if (mounted) {
        setState(() {
          _showZoomIndicator = false;
        });
      }
    });

    final position = details.localPosition;
    final Matrix4 matrix;
    if (targetScale == 1.0) {
      matrix = Matrix4.identity();
    } else {
      matrix = Matrix4.identity()
        ..translate(-position.dx * (targetScale - 1), -position.dy * (targetScale - 1))
        ..scale(targetScale);
    }

    _animation = Matrix4Tween(
      begin: _transformationController.value,
      end: matrix,
    ).animate(
      CurveTween(curve: Curves.easeInOut).animate(_animationController),
    );

    _animationController.forward(from: 0).then((_) {
      _transformationController.value = matrix;
    });

    _animation!.addListener(() {
      _transformationController.value = _animation!.value;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.all(5.w),
      child: Stack(
        children: [
          // Dismissible area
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
              child: GestureDetector(
                onDoubleTapDown: _handleDoubleTap,
                child: InteractiveViewer(
                  transformationController: _transformationController,
                  minScale: 0.5,
                  maxScale: 5.0,
                  child: HoroscopeImageWidget(
                    localImagePath: widget.localImagePath,
                    cachedImageUrl: widget.cachedImageUrl,
                    horoscopeItem: widget.horoscopeItem,
                    fit: BoxFit.contain,
                    errorWidget: (context) => Container(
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
                              'Không thể hiển thị lá số',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16.sp,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          // Zoom indicator
          if (_showZoomIndicator)
            Positioned(
              top: 80.h,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Text(
                    '${_currentScale.toStringAsFixed(1)}x',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'SVN-Gilroy',
                    ),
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
                height: 40.h,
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
                'Nhấn đúp để phóng to • Chụm/Kéo để zoom',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.8),
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w500,
                  fontFamily: 'SVN-Gilroy',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
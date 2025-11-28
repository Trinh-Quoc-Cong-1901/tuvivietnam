import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Congratulations Dialog for Free Fortune Card
/// Dialog chúc mừng nhận lá số miễn phí
class CongratulationsDialog extends StatefulWidget {
  const CongratulationsDialog({super.key});

  @override
  State<CongratulationsDialog> createState() => _CongratulationsDialogState();
}

class _CongratulationsDialogState extends State<CongratulationsDialog>
    with TickerProviderStateMixin {
  late AnimationController _treasureController;
  late AnimationController _glowController;
  late AnimationController _scaleController;

  late Animation<double> treasureRotation;
  late Animation<double> glowOpacity;
  late Animation<double> scaleAnimation;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _startAnimations();
  }

  @override
  void dispose() {
    _treasureController.dispose();
    _glowController.dispose();
    _scaleController.dispose();
    super.dispose();
  }

  void _setupAnimations() {
    // Treasure gentle rotation
    _treasureController = AnimationController(
      duration: Duration(seconds: 3),
      vsync: this,
    );
    treasureRotation = Tween<double>(
      begin: -0.05,
      end: 0.05,
    ).animate(CurvedAnimation(
      parent: _treasureController,
      curve: Curves.easeInOut,
    ));

    // Glow pulsing effect
    _glowController = AnimationController(
      duration: Duration(milliseconds: 2000),
      vsync: this,
    );
    glowOpacity = Tween<double>(
      begin: 0.4,
      end: 0.9,
    ).animate(CurvedAnimation(
      parent: _glowController,
      curve: Curves.easeInOut,
    ));

    // Scale entrance animation
    _scaleController = AnimationController(
      duration: Duration(milliseconds: 800),
      vsync: this,
    );
    scaleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _scaleController,
      curve: Curves.elasticOut,
    ));
  }

  void _startAnimations() {
    _scaleController.forward();
    Future.delayed(Duration(milliseconds: 500), () {
      _treasureController.repeat(reverse: true);
      _glowController.repeat(reverse: true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: AnimatedBuilder(
        animation: scaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: scaleAnimation.value,
            child: Container(
              width: 350.w,
              constraints: BoxConstraints(
                maxHeight: 600.h,
              ),
              decoration: BoxDecoration(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(24.r),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildHeader(),
                  _buildTreasureSection(),
                  _buildActionButton(),
                  SizedBox(height: 24.h),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  /// Build header section
  Widget _buildHeader() {
    return Padding(
      padding: EdgeInsets.only(top: 32.h, bottom: 16.h),
      child: Column(
        children: [
          Text(
            'Chúc mừng bạn nhận',
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.w500,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 8.h),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 8.h),
            
            child: Stack(
              children: [
                // Stroke outline - bottom right
                Text(
                  'Lá Số Miễn Phí',
                  style: TextStyle(
                    fontSize: 30.sp,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFCA8403), // Golden outline
                    letterSpacing: 1.2,
                  ),
                ),
                // Stroke outline - top left
                Transform.translate(
                  offset: Offset(-1.5, -1.5),
                  child: Text(
                    'Lá Số Miễn Phí',
                    style: TextStyle(
                      fontSize: 30.sp,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFCA8403), // Golden outline
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
                // Stroke outline - top right
                Transform.translate(
                  offset: Offset(1.5, -1.5),
                  child: Text(
                    'Lá Số Miễn Phí',
                    style: TextStyle(
                      fontSize: 30.sp,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFCA8403), // Golden outline
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
                // Stroke outline - bottom left
                Transform.translate(
                  offset: Offset(-1.5, 1.5),
                  child: Text(
                    'Lá Số Miễn Phí',
                    style: TextStyle(
                      fontSize: 30.sp,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFCA8403), // Golden outline
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
                // Main text (white)
                Text(
                  'Lá Số Miễn Phí',
                  style: TextStyle(
                    fontSize: 30.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Build treasure chest section with animations
  Widget _buildTreasureSection() {
    return Container(
      height: 200.h,
      width: 200.w,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Glowing effect background
          AnimatedBuilder(
            animation: glowOpacity,
            builder: (context, child) {
              return Container(
                width: 180.w,
                height: 180.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      Colors.amber.withValues(alpha: glowOpacity.value * 0.8),
                      Colors.orange.withValues(alpha: glowOpacity.value * 0.6),
                      Colors.transparent,
                    ],
                    stops: [0.0, 0.5, 1.0],
                  ),
                ),
              );
            },
          ),
          // Treasure chest image
          AnimatedBuilder(
            animation: treasureRotation,
            builder: (context, child) {
              return Transform.rotate(
                angle: treasureRotation.value,
                child: SizedBox(
                  width: 300.w,
                  height: 300.w,
                  
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16.r),
                    child: Image.asset(
                      'assets/images/gift.png',
                      
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  
  /// Build action button
  Widget _buildActionButton() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 32.w),
      child: GestureDetector(
        onTap: _handleViewFortune,
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16.r),
            gradient: LinearGradient(
              colors: [
                Color(0xFFF5E2AE),
                Color(0xFFFFFAEE),
                Color(0xFFDBC896),
                Color(0xFFFFFBF0),
                Color(0xFFF5E2AE),
              ],
              stops: [0.0, 0.25, 0.5, 0.75, 1.0],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Container(
            margin: EdgeInsets.all(2.w), // Creates 2px gradient border
            padding: EdgeInsets.symmetric(vertical: 6.h),
            decoration: BoxDecoration(
              color: Color(0xFF444CE7),
              borderRadius: BorderRadius.circular(16.r),
              boxShadow: [
                BoxShadow(
                  color: Color(0xFF444CE7).withValues(alpha: 0.5),
                  blurRadius: 8,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Center(
              child: Text(
                'Xem Luận Giải Ngay!',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _handleViewFortune() {
    // Close dialog with animation
    _scaleController.reverse().then((_) {
      Get.back();

      // Navigate to fortune reading or show message
      Get.snackbar(
        'Thông báo',
        'Chức năng luận giải sẽ được cập nhật sớm!',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: Duration(seconds: 2),
      );
    });
  }
}

/// Static method to show dialog
/// Phương thức static để hiển thị dialog
class CongratulationsDialogHelper {
  static void show() {
    Get.dialog(
      CongratulationsDialog(),
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.7),
    );
  }
}
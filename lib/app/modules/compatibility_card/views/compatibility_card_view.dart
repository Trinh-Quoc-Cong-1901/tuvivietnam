import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../core/widgets/horoscope_image_widget.dart';

class CompatibilityCardView extends StatefulWidget {
  const CompatibilityCardView({
    super.key,
    required this.primaryImageUrl,
    required this.secondaryImageUrl,
    required this.isPartner,
  });

  final String? primaryImageUrl;
  final String? secondaryImageUrl;
  final bool isPartner;

  @override
  State<CompatibilityCardView> createState() => _CompatibilityCardViewState();
}

class _CompatibilityCardViewState extends State<CompatibilityCardView> {
  int tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Material(
        color: Colors.transparent,
        child: Stack(
          children: [
            _buildCard(),

            Positioned(
              top: 80.h,
              right: 30.w,
              child: GestureDetector(
                onTap: () => Get.back(),
                child: Icon(Icons.close, color: Colors.white, size: 26.sp),
              ),
            ),

            Positioned(
              bottom: 80.h,
              left: 20.w,
              right: 20.w,
              child: _buildSwitchGroup(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard() {
    return Center(
      child: GestureDetector(
        onTap: () {},
        child: Padding(
          padding: EdgeInsets.all(8.w),
          child: Container(
            constraints: BoxConstraints(
              maxWidth: 0.86.sw,
              maxHeight: 0.62.sh,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(color: const Color(0xFFEEF4FF), width: 2),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12.r),
              child: InteractiveViewer(
                child: HoroscopeImageWidget(
                  cachedImageUrl:
                      tabIndex == 0 ? widget.primaryImageUrl : widget.secondaryImageUrl,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSwitchGroup() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Container(
        padding: EdgeInsets.all(4.w),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(25.r),
          border: Border.all(color: Colors.white, width: 1),
        ),
        child: Row(
          children: [
            _buildSwitchButton("Lá số của tôi", 0),
            _buildSwitchButton(
              widget.isPartner ? "Lá số đối tác" : "Lá số đối phương",
              1,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSwitchButton(String text, int index) {
    final isSelected = tabIndex == index;

    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => tabIndex = index),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 6.h),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF3538CD) : Colors.transparent,
            borderRadius: BorderRadius.circular(16.r),
          ),
          alignment: Alignment.center,
          child: Text(
            text,
            style: TextStyle(
              color: Colors.white,
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

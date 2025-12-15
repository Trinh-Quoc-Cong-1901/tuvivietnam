import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/custom_back_button.dart';
import '../../../core/widgets/pattern_background.dart';
import '../controllers/compatibility_result_controller.dart';

class CompatibilityResultView extends GetView<CompatibilityResultController> {
  const CompatibilityResultView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          PatternBackground.eventCountdown(),

          SafeArea(
            bottom: false,
            child: SingleChildScrollView(
              controller: controller.scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                children: [
                  _buildHeader(),
                  Container(
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(28),
                        topRight: Radius.circular(28),
                      ),
                    ),
                    padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 15.h),
                    child: Column(
                      children: [
                        _buildTabSwitcher(),
                        SizedBox(height: 20.h),
                        _buildHoroscopeCard(),
                        SizedBox(height: 32.h),
                        _buildActionButtons(),
                        SizedBox(height: 32.h),
                        _buildOverview(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          _buildFloatingUpButton(),
        ],
      ),
    );
  }

  Widget _buildFloatingUpButton() {
    return Positioned(
      right: 16.w,
      bottom: 120.h,
      child: Center(
        child: GestureDetector(
          onTap: () => controller.scrollToTop(),
          child: Container(
            width: 60.w,
            height: 60.h,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF6172F3), // #6172F3
                  Color(0xFFA4BCFD), // #A4BCFD
                ],
                stops: [0.1997, 0.9121],
              ),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Image.asset(
                'assets/icons/up.png',
                width: 32.w,
                height: 32.h,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      color: Colors.transparent,
      padding: EdgeInsets.fromLTRB(20.w, 50.h, 20.w, 10.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          TransparentBackButton(
            onTap: () => Get.offAllNamed('/compatibility-couple'),
          ),

          Text(
            'Hai lá số được tạo',
            style: TextStyle(
              fontSize: 24.sp,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),

          Image.asset(
            'assets/icons/share.png',
            width: 28.w,
            height: 28.h,
            color: Colors.white,
          ),
        ],
      ),
    );
  }

  Widget _buildTabSwitcher() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 5.h),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.black.withOpacity(0.3), width: 1.w),
        borderRadius: BorderRadius.circular(32.r),
      ),
      child: Obx(
        () => Row(
          children: [
            _tabButton("Lá số của tôi", 0),
            _tabButton("Lá số đối phương", 1),
          ],
        ),
      ),
    );
  }

  Widget _tabButton(String title, int index) {
    final isSelected = controller.selectedTab.value == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => controller.changeTab(index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          padding: EdgeInsets.symmetric(vertical: 8.h),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.backgroundBlue : Colors.white,
            borderRadius: BorderRadius.circular(28.r),
          ),
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16.5.sp,
              fontWeight: FontWeight.w600,
              color: isSelected ? AppColors.primaryDark : Colors.black87,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHoroscopeCard() {
    return Container(
      width: double.infinity,
      height: 520.h,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: Colors.grey.shade300, width: 1),
      ),
      child: const Center(
        child: Text(
          "Lá số sẽ hiển thị tại đây",
          style: TextStyle(
            fontSize: 16,
            color: Colors.grey,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          flex: 44,
          child: OutlinedButton(
            onPressed: () => Get.snackbar(
              "Thông báo",
              "Chức năng tải lá số đang phát triển",
            ),
            style: OutlinedButton.styleFrom(
              padding: EdgeInsets.symmetric(vertical: 8.h),
              foregroundColor: Color(0XFF3538CD),
              side: BorderSide(color: Color(0XFF6172F3), width: 2),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20.r),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  'assets/icons/download.png',
                  width: 28.w,
                  height: 28.h,
                ),
                SizedBox(width: 2.w),
                const Text(
                  "Tải lá số",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                ),
              ],
            ),
          ),
        ),
        SizedBox(width: 10.w),
        Expanded(
          flex: 56,
          child: ElevatedButton(
            onPressed: controller.overviewCompatibility,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              padding: EdgeInsets.symmetric(vertical: 8.h),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20.r),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  'assets/icons/matxem.png',
                  width: 28.w,
                  height: 28.h,
                  color: Colors.white,
                ),
                SizedBox(width: 2.w),
                const Text(
                  "Xem tương hợp",
                  style: TextStyle(
                    fontSize: 20,
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOverview() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: Text(
            'TỔNG QUAN LÁ SỐ',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ),

        SizedBox(height: 20),

        RichText(
          text: TextSpan(
            style: const TextStyle(
              fontSize: 18,
              color: Colors.black,
              height: 1.5,
              fontWeight: FontWeight.w500,
            ),
            children: [
              const TextSpan(
                text: "Tính cách: ",
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              const TextSpan(
                text:
                    "Trong lá số của đương số, sự kết hợp độc đáo của các yếu tố tạo nên một bức tranh tính cách và vận mệnh đầy chiều sâu. Đặc biệt, tam hợp mệnh của đương số hội tụ ",
              ),
              TextSpan(
                text: "Âm Dương Lương",
                style: TextStyle(color: Color(0XFF3538CD)),
              ),
              const TextSpan(
                text:
                    ", một tổ hợp mang ý nghĩa sâu sắc về tài lộc, công danh và phúc thiện. Đây là những người được cho là nắm giữ hồn khí của ",
              ),
              TextSpan(
                text: "Thái Âm",
                style: TextStyle(color: Color(0XFF3538CD)),
              ),
              const TextSpan(text: " (tiền tài, của cải), khí Quý của "),
              TextSpan(
                text: "Thái Dương",
                style: TextStyle(color: Color(0XFF3538CD)),
              ),
              const TextSpan(
                text:
                    " (công danh, đường quan lộ) và thiện khí của Thiên Lương (phúc đức, lòng thiện lương), từ đó hội tụ đủ cả ba yếu tố quan trọng này trong cuộc đời.\n\n",
              ),

              const TextSpan(
                text: "Tiềm năng: ",
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              const TextSpan(
                text:
                    "Với sự hiện diện của tam hợp Âm Dương Lương, đương số thường được nhìn nhận là thuộc tầng lớp cao trong xã hội, có khả năng chi phối, kiến thiết và quản lý các nguồn tài chính, vật chất quan trọng. Điều này không chỉ thể hiện ở năng lực bẩm sinh mà còn ở những cơ hội may mắn thường xuyên đến với đương số trong cuộc sống, giúp họ dễ dàng đạt được những thành tựu đáng kể.",
              ),
            ],
          ),
        ),
      ],
    );
  }
}

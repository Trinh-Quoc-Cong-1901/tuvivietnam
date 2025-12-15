import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/custom_back_button.dart';
import '../../../core/widgets/pattern_background.dart';
import '../controllers/compatibility_overview_controllers.dart';

class CompatibilityOverviewView
    extends GetView<CompatibilityOverviewController> {
  const CompatibilityOverviewView({super.key});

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
                    padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 40.h),
                    child: Column(
                      children: [
                        _buildCategoryGrid(),
                        SizedBox(height: 24.h),
                        _buildAdviceSection(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      color: Colors.transparent,
      padding: EdgeInsets.fromLTRB(20.w, 40.h, 20.w, 15.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          TransparentBackButton(onTap: () => Get.back()),
          Text(
            'Tổng Quan',
            style: TextStyle(
              fontSize: 24.sp,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          Image.asset(
            'assets/icons/tongquan.png',
            width: 40.w,
            height: 40.h,
            color: Colors.white,
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryGrid() {
    final categories = [
      {
        'image': 'assets/images/tinhcam.png',
        'title': 'Tình cảm & duyên phận',
        'subtitle': 'Đánh giá cảm xúc, mức độ gắn kết',
        'index': 1,
      },
      {
        'image': 'assets/images/lamviec.png',
        'title': 'Phong cách làm việc',
        'subtitle': 'Cách hai bạn tác động lên cuộc sống của nhau',
        'index': 2,
      },
      {
        'image': 'assets/images/taichinh.png',
        'title': 'Sự nghiệp & tài chính',
        'subtitle': 'Xem sự hỗ trợ, bổ sung và ảnh hưởng của mỗi người',
        'index': 3,
      },
      {
        'image': 'assets/images/giadinh.png',
        'title': 'Gia đạo & đời sống chung',
        'subtitle': 'Phân tích sự ổn định, cách xây dựng tổ ấm',
        'index': 4,
      },
      {
        'image': 'assets/images/concai.png',
        'title': 'Duyên con cái',
        'subtitle': 'Đường con cái, sự phù hợp trong việc nuôi dạy',
        'index': 5,
      },
      {
        'image': 'assets/images/nghiepduyen.png',
        'title': 'Nghiệp duyên & hậu vận',
        'subtitle': 'Xem mối quan hệ là phúc hay nghiệp',
        'index': 6,
      },
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16.w,
        mainAxisSpacing: 16.h,
        childAspectRatio: 0.8,
      ),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        return _buildCategoryCard(
          categories[index]['image'] as String,
          categories[index]['title'] as String,
          categories[index]['subtitle'] as String,
          categories[index]['index'] as int,
        );
      },
    );
  }

  Widget _buildCategoryCard(
    String imagePath,
    String title,
    String subtitle,
    int sectionIndex,
  ) {
    return GestureDetector(
      onTap: () => controller.navigateToDetail(sectionIndex),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 80.h,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(14.r),
                  topRight: Radius.circular(14.r),
                ),
                image: DecorationImage(
                  image: AssetImage(imagePath),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.all(10.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Image.asset(
                          'assets/icons/onright.png',
                          width: 15.w,
                          height: 15.h,
                        ),
                      ],
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: AppColors.textNeutral,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAdviceSection() {
    return GestureDetector(
      onTap: () => controller.navigateToDetail(7),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(20.w),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.textBlue, AppColors.onboardingTitle],
            stops: [0.6, 1.0],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(20.r),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Image.asset(
              'assets/icons/loikhuyen.png',
              width: 60.w,
              height: 60.h,
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Lời khuyên',
                    style: TextStyle(
                      fontSize: 22.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    '"Những lời khuyên giúp hai bạn hiểu nhau hơn và giữ được sự hòa hợp."',
                    style: TextStyle(
                      fontSize: 16.sp,
                      color: Colors.white,
                      height: 1.4,
                    ),
                  ),
                  SizedBox(height: 10.h),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 24.w,
                        vertical: 6.h,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.backgroundYellow300,
                        borderRadius: BorderRadius.circular(20.r),
                        border: Border.all(color: AppColors.white, width: 2.w),
                      ),
                      child: Text(
                        'Xem ngay',
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textBlack,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

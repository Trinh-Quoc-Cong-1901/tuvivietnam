import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/custom_back_button.dart';
import '../../../core/widgets/pattern_background.dart';
import '../controllers/compatibility_overview_controllers.dart';
import '../../horoscope_interpretation/models/palace_info.dart';
import '../../horoscope_interpretation/widgets/palace_card.dart';
import '../../horoscope_interpretation/widgets/advice_card.dart';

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
      padding: EdgeInsets.fromLTRB(18.w, 12.h, 12.w, 18.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          TransparentBackButton(onTap: () => Get.back()),
          Text(
            'Tổng Quan',
            style: TextStyle(
              fontSize: 22.sp,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          Image.asset(
            'assets/icons/luangiailaso.png',
            width: 40.w,
            height: 40.h,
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
        childAspectRatio: 0.79,
      ),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final palace = PalaceInfo(
          name: categories[index]['title'] as String,
          description: categories[index]['subtitle'] as String,
          imagePath: categories[index]['image'] as String,
          backgroundColor: AppColors.primary,
        );
        return PalaceCard(
          palace: palace,
          onTap: () =>
              controller.navigateToDetail(categories[index]['index'] as int),
          showFullText: true,
        );
      },
    );
  }

  Widget _buildAdviceSection() {
    return AdviceCard(
      title: 'Lời khuyên',
      subtitle: '"Những lời khuyên giúp hai bạn hiểu nhau hơn và giữ được sự hòa hợp."',
      onTap: () => controller.navigateToDetail(7),
    );
  }
}

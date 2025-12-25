// lib/modules/fortune_result/widgets/suggested_date_item.dart
import 'package:tu_vi_dau_so/config/assets_path.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../shared/components/date_detail/views/widgets/score_display_widget.dart';

class SuggestedDateItem extends StatelessWidget {
  final String solarDateString;
  final String lunarDateString;
  final List<String> goodHours;
  final Map<String, dynamic>
      score1; // {label: String, score: double, color: Color, icon: IconData}
  final Map<String, dynamic>? score2; // Optional for second person
  final int? totalTabooCount; // New field for taboo count
  final VoidCallback? onScoreDetailTap; // New callback for navigation

  const SuggestedDateItem({
    super.key,
    required this.solarDateString,
    required this.lunarDateString,
    required this.goodHours,
    required this.score1,
    this.score2,
    this.totalTabooCount,
    this.onScoreDetailTap,
  });

  @override
  Widget build(BuildContext context) {
    // Commented out unused variable
    // final String hoursString = goodHours.map((h) => h.trim()).join('; ');
    // final String finalHoursText = hoursString.isNotEmpty ? '$hoursString.' : '';

    return GestureDetector(
      onTap: onScoreDetailTap,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFFCF9F3),
          borderRadius: BorderRadius.circular(4.r),
          border: Border.all(
            color: const Color(0xFFEFE4D2),
            width: 1.w,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                flex: 8,
                child: Padding(
                  padding: EdgeInsets.only(
                    top: 12.h,
                    bottom: 12.h,
                    left: 10.w,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                solarDateString,
                                style: TextStyle(
                                  fontSize: 18.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Padding(
                                padding: EdgeInsets.only(
                                    right: 10
                                        .w), // Khoảng cách cố định từ bên phải
                                child: Image.asset(
                                  IconsPath.icArrow2,
                                  width: 24.w,
                                  height: 24.h,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            lunarDateString,
                            style: TextStyle(
                              fontSize: 18.sp,
                              color: Colors.grey[700],
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 6.h),
                      // Hiển thị phần Phạm (taboos) - cộng tổng
                      if (totalTabooCount != null && totalTabooCount! > 0)
                        _buildTabooSection(),

                      // Column(
                      //   crossAxisAlignment: CrossAxisAlignment.start,
                      //   children: [
                      //     // Hàng 1: Icon và Label
                      //     Row(
                      //       children: [
                      //         const Text("⏰"),
                      //         SizedBox(width: 4.w),
                      //         Text(
                      //           "Giờ tốt:",
                      //           style: TextStyle(
                      //               fontSize: 18.sp,
                      //               fontWeight: FontWeight.w500,
                      //               color: Colors.grey[800]),
                      //         ),
                      //       ],
                      //     ),
                      //     // Hàng 2: Danh sách giờ (thụt vào)
                      //     Padding(
                      //       padding: EdgeInsets.only(
                      //           top: 2.h), // Thụt lề so với icon
                      //       child: Text(
                      //         finalHoursText,
                      //         style: TextStyle(
                      //             fontSize: 16.sp, color: Colors.grey[800]),
                      //       ),
                      //     ),
                      //   ],
                      // ),
                      // <<< END: CẬP NHẬT LAYOUT GIỜ TỐT >>>
                    ],
                  ),
                ),
              ),
              VerticalDivider(
                color: const Color(0xFFEFE4D2),
                width: 1.w,
                thickness: 1.w,
              ),
              Expanded(
                flex: 3,
                child: ScoreDisplayWidget(
                  score1: score1,
                  score2: score2,
                  onTap:
                      null, // Disable tap on score widget since whole item is tappable
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Build taboo section showing total count
  Widget _buildTabooSection() {
    return Row(
      children: [
        Icon(
          Icons.warning,
          color: Colors.red,
          size: 16.sp,
        ),
        SizedBox(width: 4.w),
        Text(
          "Phạm: $totalTabooCount yếu tố",
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.w500,
            color: Colors.red,
          ),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ScrollableYearTabs extends StatelessWidget {
  final List<int> years;
  final TabController tabController;
  // <<< SỬA ĐỔI: Thay vì RxInt, widget này chỉ cần nhận giá trị int thông thường >>>
  final int selectedTabIndex;
  final Function(int, {bool fromView}) onTabTapped;
  final Map<int, GlobalKey> yearTabKeys;
  final ScrollController scrollController;
  final List<String> yearCanChi;

  const ScrollableYearTabs({
    Key? key,
    required this.years,
    required this.tabController,
    required this.selectedTabIndex, // <<< SỬA ĐỔI: Kiểu dữ liệu là int
    required this.onTabTapped,
    required this.yearTabKeys,
    required this.scrollController,
    required this.yearCanChi,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 60.h,
      color: Colors.white,
      padding: EdgeInsets.symmetric(vertical: 8.h),
      // <<< SỬA ĐỔI: Bỏ Obx ở đây >>>
      child: ListView.builder(
        controller: scrollController,
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 12.w),
        itemCount: years.length,
        itemBuilder: (context, index) {
          // <<< SỬA ĐỔI: Sử dụng trực tiếp selectedTabIndex (kiểu int) >>>
          final bool isSelected = selectedTabIndex == index;

          return GestureDetector(
            key: yearTabKeys[index],
            onTap: () => onTabTapped(index, fromView: true),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: EdgeInsets.symmetric(horizontal: 4.w),
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFF00B732) : Colors.grey[200],
                borderRadius: BorderRadius.circular(20.r),
              ),
              alignment: Alignment.center,
              child: Text(
                "${years[index]} (${yearCanChi[index]})",
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.black87,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  fontSize: 16.sp,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

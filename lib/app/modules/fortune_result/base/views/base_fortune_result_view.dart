import 'package:tu_vi_dau_so/app/modules/fortune_result/base/controllers/base_fortune_result_controller.dart';
import 'package:tu_vi_dau_so/app/modules/fortune_result/base/models/base_models.dart';
import 'package:tu_vi_dau_so/app/data/models/business_shared_data.dart';
import 'package:tu_vi_dau_so/app/modules/fortune_result/widgets/scrollable_year_tabs.dart';
import 'package:tu_vi_dau_so/app/modules/fortune_result/widgets/result_person_info_card.dart';
import 'package:tu_vi_dau_so/app/modules/fortune_result/widgets/suggested_date_item.dart';
import 'package:tu_vi_dau_so/app/modules/fortune_result/widgets/section_card.dart';
import 'package:tu_vi_dau_so/app/modules/fortune_result/widgets/fortune_result_actions_widget.dart';
import 'package:tu_vi_dau_so/app/modules/fortune_result/widgets/result_sorter_widget.dart';
import 'package:tu_vi_dau_so/app/modules/fortune/controllers/business_result_base_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

abstract class BaseFortuneResultView<T extends BaseFortuneResultController>
    extends GetView<T> {
  const BaseFortuneResultView({Key? key}) : super(key: key);

  String get appBarTitle;
  String get personInfoTitle;
  String get scoreLabel => 'Điểm';
  bool get showScoreLabel => true;

  Widget? buildAdditionalSections(BaseYearAnalysis yearData) => null;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          appBarTitle,
          style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF0F5925),
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Get.back(),
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        if (controller.yearlyAnalyses.isEmpty ||
            controller.tabController == null) {
          return Center(
              child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text(
                      "Không có dữ liệu kết quả để hiển thị hoặc có lỗi xảy ra. Vui lòng thử lại.",
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 18.sp, color: Colors.grey))));
        }
        return Column(
          children: [
            Obx(() => ScrollableYearTabs(
                  years: controller.yearlyAnalyses
                      .map((e) => e.lunarYear)
                      .toList(),
                  yearCanChi: controller.yearlyAnalyses
                      .map((e) => e.lunarYearCanChi)
                      .toList(),
                  tabController: controller.tabController!,
                  selectedTabIndex: controller.selectedTabIndex.value,
                  onTabTapped: controller.onYearTabTapped,
                  yearTabKeys: controller.yearTabKeys,
                  scrollController: controller.scrollController,
                )),
            Expanded(
              child: TabBarView(
                controller: controller.tabController,
                children: controller.yearlyAnalyses.map((yearData) {
                  return buildYearlyAnalysisContent(yearData);
                }).toList(),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget buildYearlyAnalysisContent(BaseYearAnalysis yearData) {
    int currentYearIndex = controller.yearlyAnalyses.indexOf(yearData);
    final personInfo = yearData.getPersonInfo();

    return SingleChildScrollView(
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionCard(
            title: 'THÔNG TIN NGƯỜI XEM',
            child: ResultPersonInfoCard(
              // title: "$personInfoTitle (năm ${yearData.lunarYear} ÂL):",
              name: personInfo.name,
              solarBirthDate: personInfo.solarBirthDate,
              lunarBirthDate: personInfo.lunarBirthDate,
              age: personInfo.age,
              element: personInfo.element,
              dateRangeString: controller.selectedDateRangeString,
            ),
          ),
          SizedBox(height: 16.h),
          if (buildAdditionalSections(yearData) != null) ...[
            buildAdditionalSections(yearData)!,
            SizedBox(height: 16.h),
          ],
          SectionCard(
            title: 'DANH SÁCH ĐIỂM THEO NGÀY',
            child: buildSuggestedDatesSection(yearData, currentYearIndex),
          ),
          SizedBox(height: 16.h),
          FortuneResultActionsWidget(actions: [
            FortuneActionItem(
                icon: Icons.save_alt_outlined,
                label: "Lưu kết quả",
                onPressed: controller.saveResult),
            FortuneActionItem(
                icon: Icons.refresh_outlined,
                label: "Xem lại",
                onPressed: () => Get.back()),
          ]),
        ],
      ),
    );
  }

  Widget buildSuggestedDatesSection(BaseYearAnalysis yearData, int yearIndex) {
    final suggestedDays = yearData.getSuggestedDays();

    return Column(
      children: [
        Obx(() => ResultSorterWidget<SortType>(
              currentSortType: controller.currentSortType.value,
              items: const [
                DropdownMenuItem(
                    value: SortType.totalScoreDesc,
                    child: Text("Điểm giảm dần")),
                DropdownMenuItem(
                    value: SortType.dateAsc, child: Text("Ngày tăng dần")),
              ],
              onChanged: (SortType? newValue) {
                if (newValue != null) {
                  controller.sortSuggestedDates(newValue, yearIndex);
                }
              },
            )),
        SizedBox(height: 10.h),
        if (suggestedDays.isEmpty)
          Padding(
            padding: EdgeInsets.symmetric(vertical: 20.h),
            child: Text(
                "Không tìm thấy ngày nào phù hợp. Vui lòng thử chọn khoảng thời gian khác.",
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 16.sp,
                    fontStyle: FontStyle.italic,
                    color: Colors.grey[700])),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: suggestedDays.length,
            itemBuilder: (context, index) {
              final dateInfo = suggestedDays[index];
              // Get totalTabooCount safely using dynamic check
              int? totalTabooCount;
              try {
                final dynamic dynDateInfo = dateInfo;
                totalTabooCount = dynDateInfo.totalTabooCount as int?;
              } catch (_) {
                totalTabooCount = null;
              }

              return SuggestedDateItem(
                solarDateString: dateInfo.solarDateString,
                lunarDateString: dateInfo.lunarDateString,
                goodHours: dateInfo.goodHours,
                score1: {
                  'score': dateInfo.score,
                  'color': dateInfo.scoreColor,
                  'icon': dateInfo.scoreIcon,
                  'description': dateInfo.scoreDescription,
                },
                totalTabooCount: totalTabooCount,
                onScoreDetailTap: (controller is BusinessResultBaseController &&
                        totalTabooCount != null &&
                        dateInfo is SuggestedBusinessDayInfo)
                    ? () {
                        (controller as BusinessResultBaseController)
                            .navigateToDateDetail(
                                dateInfo as SuggestedBusinessDayInfo);
                      }
                    : null,
              );
            },
            separatorBuilder: (context, index) => SizedBox(height: 10.h),
          ),
      ],
    );
  }
}

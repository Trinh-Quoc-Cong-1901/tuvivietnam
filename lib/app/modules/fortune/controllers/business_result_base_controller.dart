import 'package:get/get.dart';
import 'package:tu_vi_dau_so/app/modules/fortune_result/base/controllers/base_fortune_result_controller.dart';
import 'package:tu_vi_dau_so/app/data/models/business_shared_data.dart';

/// Base controller for business result features
/// Controller cơ sở cho các tính năng kết quả business
abstract class BusinessResultBaseController extends BaseFortuneResultController<
    BusinessPersonInfo,
    BusinessYearAnalysis,
    SuggestedBusinessDayInfo> {

  // --- ABSTRACT PROPERTIES ---
  @override
  String get purposeCode;

  @override
  String get saveResultTitle;

  @override
  String get viewedItemType;

  @override
  String get restorationLogMessage;

  @override
  String get calculationLogMessage;

  // --- ABSTRACT METHODS ---
  @override
  BusinessPersonInfo createPersonInfoFromJson(Map<String, dynamic> json) {
    return BusinessPersonInfo.fromJson(json);
  }

  @override
  BusinessYearAnalysis createYearAnalysisFromJson(Map<String, dynamic> json) {
    return BusinessYearAnalysis.fromJson(json);
  }

  @override
  BusinessYearAnalysis createYearAnalysis({
    required int lunarYear,
    required String lunarYearCanChi,
    required BusinessPersonInfo personInfoForYear,
    required String dateRangeString,
    required List<SuggestedBusinessDayInfo> suggestedDaysForYear,
    Map<String, dynamic>? additionalData,
  }) {
    return BusinessYearAnalysis(
      lunarYear: lunarYear,
      lunarYearCanChi: lunarYearCanChi,
      personInfo: personInfoForYear,
      suggestedDays: suggestedDaysForYear,
    );
  }

  /// Navigate to date detail page
  /// Điều hướng đến trang chi tiết ngày
  void navigateToDateDetail(SuggestedBusinessDayInfo dateInfo) {
    // Implementation will depend on the specific route
    // This is a placeholder method
    Get.toNamed('/date-detail', arguments: {
      'dateInfo': dateInfo.toJson(),
      'personInfo': originalPersonInfo.toJson(),
    });
  }
}
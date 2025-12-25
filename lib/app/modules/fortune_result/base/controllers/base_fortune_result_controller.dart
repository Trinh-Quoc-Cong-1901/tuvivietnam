import 'package:tu_vi_dau_so/app/modules/fortune_result/base/models/base_models.dart';
import 'package:tu_vi_dau_so/app/modules/fortune_result/controllers/fortune_result_ui_helpers.dart';
import 'package:tu_vi_dau_so/app/utils/logger_utils.dart';
import 'package:tu_vi_dau_so/app/utils/snackbar_utils.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:uuid/uuid.dart';
import 'package:tu_vi_dau_so/app/data/models/viewed_item_model.dart';
import 'package:tu_vi_dau_so/app/services/viewed_items_service.dart';

abstract class BaseFortuneResultController<T extends BasePersonInfo, 
    Y extends BaseYearAnalysis, S extends BaseSuggestedDayInfo> 
    extends GetxController 
    with GetSingleTickerProviderStateMixin, FortuneResultUIHelpers {
  
  final ViewedItemsService _viewedItemsService = Get.find();
  final Uuid _uuid = const Uuid();
  
  final ScrollController scrollController = ScrollController();
  final Map<int, GlobalKey> yearTabKeys = {};
  TabController? tabController;
  
  late T originalPersonInfo;
  late List<int> lunarYearsForTabs;
  late DateTime selectedSolarFromDate;
  late DateTime selectedSolarToDate;
  late DateTime actualPersonBirthDateLunar;
  late String selectedDateRangeString;
  
  final RxList<Y> yearlyAnalyses = <Y>[].obs;
  final RxBool isLoading = true.obs;
  final RxInt selectedTabIndex = 0.obs;
  final Rx<SortType> currentSortType = SortType.totalScoreDesc.obs;
  
  String get purposeCode;
  String get saveResultTitle;
  String get viewedItemType;
  String get restorationLogMessage;
  String get calculationLogMessage;
  
  T createPersonInfoFromJson(Map<String, dynamic> json);
  Y createYearAnalysisFromJson(Map<String, dynamic> json);
  Y createYearAnalysis({
    required int lunarYear,
    required String lunarYearCanChi,
    required T personInfoForYear,
    required String dateRangeString,
    required List<S> suggestedDaysForYear,
    Map<String, dynamic>? additionalData,
  });
  
  List<S> calculateSuggestedDates({
    required int lunarYear,
    required DateTime solarFromDate,
    required DateTime solarToDate,
    required DateTime personSolarBirthDate,
  });
  
  void sortDates(List<S> dates, SortType sortType);
  
  @override
  void onInit() {
    super.onInit();
    _loadDataFromArgumentsAndProcess();
  }
  
  @override
  void onClose() {
    tabController?.dispose();
    scrollController.dispose();
    super.onClose();
  }
  
  void initializeTabController() {
    if (lunarYearsForTabs.isNotEmpty) {
      tabController?.dispose();
      tabController = TabController(length: lunarYearsForTabs.length, vsync: this);
      tabController!.addListener(() {
        if (!tabController!.indexIsChanging) {
          if (selectedTabIndex.value != tabController!.index) {
            onYearTabTapped(tabController!.index, fromView: false);
          }
        }
      });
      yearTabKeys.clear();
      for (int i = 0; i < lunarYearsForTabs.length; i++) {
        yearTabKeys[i] = GlobalKey();
      }
    }
  }
  
  void onYearTabTapped(int index, {bool fromView = true}) {
    if (selectedTabIndex.value == index && fromView) return;
    
    selectedTabIndex.value = index;
    
    if (fromView) {
      tabController?.animateTo(index);
    }
    
    final key = yearTabKeys[index];
    if (key != null && key.currentContext != null) {
      Scrollable.ensureVisible(
        key.currentContext!,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
        alignment: 0.5,
      );
    }
  }
  
  Future<void> _loadDataFromArgumentsAndProcess() async {
    isLoading.value = true;
    try {
      if (Get.arguments == null || Get.arguments is! Map<String, dynamic>) {
        throw Exception("Không có hoặc sai dữ liệu truyền vào.");
      }
      final Map<String, dynamic> args = Get.arguments;
      
      if (args['isRestored'] == true) {
        LoggerUtils.info(restorationLogMessage);
        _restoreFromSavedData(args);
      } else {
        LoggerUtils.info(calculationLogMessage);
        lunarYearsForTabs = List<int>.from(args['lunarYearsForTabs'] ?? []);
        if (lunarYearsForTabs.isEmpty) {
          throw Exception("Không có năm Âm lịch nào để xử lý.");
        }
        
        // Handle different argument names from different modules
        if (args.containsKey('originalTravelerInfoInput')) {
          originalPersonInfo = args['originalTravelerInfoInput'];
        } else if (args.containsKey('originalViewerInfoInput')) {
          originalPersonInfo = args['originalViewerInfoInput'];
        } else if (args.containsKey('originalUserInfoInput')) {
          originalPersonInfo = args['originalUserInfoInput'];
        } else if (args.containsKey('originalOwnerInfoInput')) {
          originalPersonInfo = args['originalOwnerInfoInput'];
        } else if (args.containsKey('originalSignerInfoInput')) {
          originalPersonInfo = args['originalSignerInfoInput'];
        } else {
          originalPersonInfo = args['originalPersonInfo'];
        }
        
        selectedSolarFromDate = args['selectedSolarFromDate'];
        selectedSolarToDate = args['selectedSolarToDate'];
        
        if (args.containsKey('actualTravelerBirthDateLunar')) {
          actualPersonBirthDateLunar = args['actualTravelerBirthDateLunar'];
        } else if (args.containsKey('actualViewerBirthDateLunar')) {
          actualPersonBirthDateLunar = args['actualViewerBirthDateLunar'];
        } else if (args.containsKey('actualUserBirthDateLunar')) {
          actualPersonBirthDateLunar = args['actualUserBirthDateLunar'];
        } else if (args.containsKey('actualOwnerBirthDateLunar')) {
          actualPersonBirthDateLunar = args['actualOwnerBirthDateLunar'];
        } else if (args.containsKey('actualSignerBirthDateLunar')) {
          actualPersonBirthDateLunar = args['actualSignerBirthDateLunar'];
        } else {
          actualPersonBirthDateLunar = args['actualPersonBirthDateLunar'];
        }
        selectedDateRangeString = args['selectedDateRangeString'] ?? 'N/A';
        
        initializeTabController();
        await processYearlyData();
      }
    } catch (e, s) {
      LoggerUtils.error("Lỗi khi xử lý dữ liệu", e, s);
      yearlyAnalyses.clear();
    } finally {
      isLoading.value = false;
    }
  }
  
  void _restoreFromSavedData(Map<String, dynamic> savedArgs) {
    try {
      LoggerUtils.info("Starting restore for module: $viewedItemType");
      LoggerUtils.info("SavedArgs keys: ${savedArgs.keys.toList()}");
      
      final List<dynamic> rawAnalyses = savedArgs['yearlyAnalyses'] ?? [];
      LoggerUtils.info("Found ${rawAnalyses.length} yearly analyses to restore");
      
      final restoredAnalyses = rawAnalyses
          .map((json) => createYearAnalysisFromJson(Map<String, dynamic>.from(json)))
          .toList();
      yearlyAnalyses.value = restoredAnalyses;
      
      // Handle different saved data formats
      Map<String, dynamic> personInfoData;
      String foundKey = '';
      if (savedArgs.containsKey('originalTravelerInfoInput')) {
        foundKey = 'originalTravelerInfoInput';
        personInfoData = Map<String, dynamic>.from(savedArgs['originalTravelerInfoInput']);
      } else if (savedArgs.containsKey('originalViewerInfoInput')) {
        foundKey = 'originalViewerInfoInput';
        personInfoData = Map<String, dynamic>.from(savedArgs['originalViewerInfoInput']);
      } else if (savedArgs.containsKey('originalUserInfoInput')) {
        foundKey = 'originalUserInfoInput';
        personInfoData = Map<String, dynamic>.from(savedArgs['originalUserInfoInput']);
      } else if (savedArgs.containsKey('originalOwnerInfoInput')) {
        foundKey = 'originalOwnerInfoInput';
        personInfoData = Map<String, dynamic>.from(savedArgs['originalOwnerInfoInput']);
      } else if (savedArgs.containsKey('originalSignerInfoInput')) {
        foundKey = 'originalSignerInfoInput';
        personInfoData = Map<String, dynamic>.from(savedArgs['originalSignerInfoInput']);
      } else {
        foundKey = 'originalPersonInfo';
        personInfoData = Map<String, dynamic>.from(savedArgs['originalPersonInfo']);
      }
      
      LoggerUtils.info("Using person info from key: $foundKey");
      originalPersonInfo = createPersonInfoFromJson(personInfoData);
      selectedDateRangeString = savedArgs['selectedDateRangeString'] ?? 'N/A';
      lunarYearsForTabs = restoredAnalyses.map((e) => e.lunarYear).toList();
      LoggerUtils.info("Restore successful, initializing tab controller");
      initializeTabController();
    } catch (e, s) {
      LoggerUtils.error("Lỗi khi khôi phục dữ liệu đã lưu cho module $viewedItemType", e, s);
      yearlyAnalyses.clear();
    }
  }
  
  Future<void> processYearlyData();
  
  void sortSuggestedDates(SortType sortType, int yearIndex) {
    if (yearIndex < 0 || yearIndex >= yearlyAnalyses.length) return;
    currentSortType.value = sortType;
    Y currentYearData = yearlyAnalyses[yearIndex];
    List<S> sortedList = List<S>.from(currentYearData.getSuggestedDays());
    sortDates(sortedList, sortType);
    
    yearlyAnalyses[yearIndex] = createYearAnalysis(
      lunarYear: currentYearData.lunarYear,
      lunarYearCanChi: currentYearData.lunarYearCanChi,
      personInfoForYear: currentYearData.getPersonInfo() as T,
      dateRangeString: selectedDateRangeString,
      suggestedDaysForYear: sortedList,
      additionalData: currentYearData.toJson(),
    );
  }
  
  Future<void> saveResult() async {
    try {
      final String title = saveResultTitle;
      
      // Save with appropriate field name based on module type
      final argumentsToSave = {
        'isRestored': true,
        'selectedDateRangeString': selectedDateRangeString,
        'yearlyAnalyses': yearlyAnalyses.map((e) => e.toJson()).toList(),
      };
      
      // Use the appropriate field name based on the viewed item type
      if (viewedItemType == 'xuat_hanh_result') {
        argumentsToSave['originalTravelerInfoInput'] = originalPersonInfo.toJson();
      } else if (viewedItemType == 'doi_ban_tho_result') {
        argumentsToSave['originalViewerInfoInput'] = originalPersonInfo.toJson();
      } else if (viewedItemType == 'cung_sao_giai_han_result') {
        argumentsToSave['originalUserInfoInput'] = originalPersonInfo.toJson();
      } else if (viewedItemType == 'nhan_cong_viec_result') {
        argumentsToSave['originalUserInfoInput'] = originalPersonInfo.toJson();
      } else if (viewedItemType == 'cau_an_result') {
        argumentsToSave['originalUserInfoInput'] = originalPersonInfo.toJson();
      } else if (viewedItemType == 'thi_cu_result') {
        argumentsToSave['originalUserInfoInput'] = originalPersonInfo.toJson();
      } else if (viewedItemType == 'mua_xe_result') {
        argumentsToSave['originalUserInfoInput'] = originalPersonInfo.toJson();
      } else if (viewedItemType == 'xem_ngay_tot_xau_result') {
        argumentsToSave['originalViewerInfoInput'] = originalPersonInfo.toJson();
      } else if (viewedItemType == 'khai_truong_result') {
        argumentsToSave['originalOwnerInfoInput'] = originalPersonInfo.toJson();
      } else if (viewedItemType == 'hop_dong_result') {
        argumentsToSave['originalSignerInfoInput'] = originalPersonInfo.toJson();
      } else {
        argumentsToSave['originalPersonInfo'] = originalPersonInfo.toJson();
      }
      
      final viewedItem = ViewedItem(
        id: _uuid.v4(),
        title: title,
        type: viewedItemType,
        arguments: argumentsToSave,
        createdAt: DateTime.now(),
      );
      
      await _viewedItemsService.saveItem(viewedItem);
      SnackbarUtils.showSuccess("Đã lưu kết quả thành công!");
    } catch (e, s) {
      LoggerUtils.error("Lỗi khi lưu kết quả", e, s);
      SnackbarUtils.showError("Không thể lưu kết quả. Vui lòng thử lại.");
    }
  }
}
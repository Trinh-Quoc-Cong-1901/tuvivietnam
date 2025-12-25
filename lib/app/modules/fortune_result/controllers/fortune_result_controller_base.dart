import 'package:tu_vi_dau_so/app/data/models/viewed_item_model.dart';
import 'package:tu_vi_dau_so/app/services/viewed_items_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:uuid/uuid.dart';

abstract class FortuneResultControllerBase<T, U, V> extends GetxController
    with GetSingleTickerProviderStateMixin {
  // --- DEPENDENCIES ---
  final ViewedItemsService viewedItemsService = Get.find();
  final Uuid uuid = const Uuid();

  // --- UI CONTROLLERS ---
  final ScrollController scrollController = ScrollController();
  final Map<int, GlobalKey> yearTabKeys = {};
  TabController? tabController;

  // --- RX STATE ---
  final RxList<T> yearlyAnalyses = <T>[].obs;
  final RxBool isLoading = true.obs;
  final RxInt selectedTabIndex = 0.obs;
  final Rx<U> currentSortType;

  // --- ORIGINAL INPUT DATA ---
  late List<int> lunarYearsForTabs;
  late String selectedDateRangeString;
  late V originalInputData; // Generic data holder

  FortuneResultControllerBase(U initialSortType)
      : currentSortType = initialSortType.obs;

  // --- ABSTRACT METHODS (for child classes to implement) ---
  @protected
  Future<void> processYearlyData();

  @protected
  void restoreFromSavedData(Map<String, dynamic> savedArgs);

  @protected
  String get itemTypeForSaving;

  @protected
  String get titleForSaving;

  @protected
  Map<String, dynamic> get argumentsToSave;

  void sortSuggestedDates(U sortType, int yearIndex);

  // --- LIFECYCLE METHODS ---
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

  // --- COMMON LOGIC ---
  void _initializeTabController() {
    if (lunarYearsForTabs.isNotEmpty) {
      tabController?.dispose();
      tabController =
          TabController(length: lunarYearsForTabs.length, vsync: this);
      tabController!.addListener(() {
        if (!tabController!.indexIsChanging &&
            selectedTabIndex.value != tabController!.index) {
          onYearTabTapped(tabController!.index, fromView: false);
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
        restoreFromSavedData(args);
      } else {
        await processYearlyData();
      }
    } catch (e) {
      yearlyAnalyses.clear();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> saveResult() async {
    try {
      final viewedItem = ViewedItem(
        id: uuid.v4(),
        title: titleForSaving,
        type: itemTypeForSaving,
        arguments: argumentsToSave,
        createdAt: DateTime.now(),
      );
      await viewedItemsService.saveItem(viewedItem);
      // SnackbarUtils.showSuccess("Đã lưu kết quả thành công!");
    } catch (e) {
      // SnackbarUtils.showError("Không thể lưu kết quả. Vui lòng thử lại.");
    }
  }
}

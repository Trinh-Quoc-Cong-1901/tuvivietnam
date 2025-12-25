import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:tu_vi_dau_so/app/core/services/lunar_service.dart';
import 'package:tu_vi_dau_so/app/utils/logger_utils.dart';
import 'package:tu_vi_dau_so/app/utils/snackbar_utils.dart';

/// Base controller for single person fortune telling features
/// Controller cơ sở cho các tính năng tử vi một người
abstract class SinglePersonBaseController extends GetxController {

  // --- ABSTRACT PROPERTIES ---
  /// Label for the person (e.g., "người xem ngày", "người di chuyển")
  String get personLabel;

  /// Title for birth date picker
  String get birthDatePickerTitle;

  /// Error message for this specific feature
  String get errorMessage;

  /// Route name for result page
  String get routeName;

  // --- ABSTRACT METHODS ---
  /// Create person info object from dates
  dynamic createPersonInfo(DateTime solarDate, DateTime lunarDate);

  /// Get key name for storing original person info in arguments
  String getPersonInfoKey();

  /// Get key name for storing lunar birth date in arguments
  String getLunarBirthDateKey();

  // --- OBSERVABLES ---
  final Rx<DateTime?> selectedBirthDate = Rx<DateTime?>(null);
  final RxBool isLoading = false.obs;
  final Rx<DateTime?> selectedFromDate = Rx<DateTime?>(null);
  final Rx<DateTime?> selectedToDate = Rx<DateTime?>(null);

  // --- COMPUTED PROPERTIES ---
  bool get canProceed =>
      selectedBirthDate.value != null &&
      selectedFromDate.value != null &&
      selectedToDate.value != null &&
      selectedFromDate.value!.isBefore(selectedToDate.value!);

  String get birthDateText {
    final date = selectedBirthDate.value;
    if (date == null) return 'Chọn ngày sinh';
    return DateFormat('dd/MM/yyyy').format(date);
  }

  String get fromDateText {
    final date = selectedFromDate.value;
    if (date == null) return 'Từ ngày';
    return DateFormat('dd/MM/yyyy').format(date);
  }

  String get toDateText {
    final date = selectedToDate.value;
    if (date == null) return 'Đến ngày';
    return DateFormat('dd/MM/yyyy').format(date);
  }

  // --- METHODS ---
  /// Select birth date
  Future<void> selectBirthDate() async {
    try {
      final DateTime? picked = await showDatePicker(
        context: Get.context!,
        initialDate: selectedBirthDate.value ?? DateTime.now().subtract(const Duration(days: 365 * 25)),
        firstDate: DateTime(1900),
        lastDate: DateTime.now(),
        helpText: birthDatePickerTitle,
        fieldHintText: 'dd/mm/yyyy',
        fieldLabelText: 'Ngày sinh',
        cancelText: 'Hủy',
        confirmText: 'Chọn',
      );

      if (picked != null) {
        selectedBirthDate.value = picked;
        LoggerUtils.info('Selected birth date: ${DateFormat('dd/MM/yyyy').format(picked)}');
      }
    } catch (e, s) {
      LoggerUtils.error('Error selecting birth date', e, s);
      SnackbarUtils.showError('Lỗi khi chọn ngày sinh');
    }
  }

  /// Select from date
  Future<void> selectFromDate() async {
    try {
      final DateTime? picked = await showDatePicker(
        context: Get.context!,
        initialDate: selectedFromDate.value ?? DateTime.now(),
        firstDate: DateTime.now(),
        lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
        helpText: 'Chọn ngày bắt đầu',
        fieldHintText: 'dd/mm/yyyy',
        fieldLabelText: 'Từ ngày',
        cancelText: 'Hủy',
        confirmText: 'Chọn',
      );

      if (picked != null) {
        selectedFromDate.value = picked;

        // Auto-adjust to date if needed
        if (selectedToDate.value != null && picked.isAfter(selectedToDate.value!)) {
          selectedToDate.value = picked.add(const Duration(days: 30));
        }

        LoggerUtils.info('Selected from date: ${DateFormat('dd/MM/yyyy').format(picked)}');
      }
    } catch (e, s) {
      LoggerUtils.error('Error selecting from date', e, s);
      SnackbarUtils.showError('Lỗi khi chọn ngày bắt đầu');
    }
  }

  /// Select to date
  Future<void> selectToDate() async {
    try {
      final DateTime minDate = selectedFromDate.value ?? DateTime.now();
      final DateTime? picked = await showDatePicker(
        context: Get.context!,
        initialDate: selectedToDate.value ?? minDate.add(const Duration(days: 30)),
        firstDate: minDate,
        lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
        helpText: 'Chọn ngày kết thúc',
        fieldHintText: 'dd/mm/yyyy',
        fieldLabelText: 'Đến ngày',
        cancelText: 'Hủy',
        confirmText: 'Chọn',
      );

      if (picked != null) {
        selectedToDate.value = picked;
        LoggerUtils.info('Selected to date: ${DateFormat('dd/MM/yyyy').format(picked)}');
      }
    } catch (e, s) {
      LoggerUtils.error('Error selecting to date', e, s);
      SnackbarUtils.showError('Lỗi khi chọn ngày kết thúc');
    }
  }

  /// Process and navigate to result
  Future<void> processAndNavigate() async {
    if (!canProceed) {
      SnackbarUtils.showWarning('Vui lòng chọn đủ thông tin');
      return;
    }

    try {
      isLoading.value = true;
      LoggerUtils.info('Starting process for $personLabel');

      final birthDate = selectedBirthDate.value!;
      final fromDate = selectedFromDate.value!;
      final toDate = selectedToDate.value!;

      // Convert solar birth date to lunar
      final lunarBirthDate = LunarService.getSolarToLunar(birthDate);
      final lunarDateTime = DateTime(lunarBirthDate.year, lunarBirthDate.month, lunarBirthDate.day);

      // Create person info
      final personInfo = createPersonInfo(birthDate, lunarDateTime);

      // Generate lunar years for processing
      final lunarYears = _getLunarYearsInRange(fromDate, toDate);

      // Prepare arguments for navigation
      final arguments = {
        getPersonInfoKey(): personInfo,
        getLunarBirthDateKey(): lunarDateTime,
        'selectedSolarFromDate': fromDate,
        'selectedSolarToDate': toDate,
        'lunarYearsForTabs': lunarYears,
        'selectedDateRangeString': '${DateFormat('dd/MM/yyyy').format(fromDate)} - ${DateFormat('dd/MM/yyyy').format(toDate)}',
      };

      LoggerUtils.info('Navigating to $routeName with arguments: ${arguments.keys.toList()}');

      // Navigate to result page
      Get.toNamed(routeName, arguments: arguments);

    } catch (e, s) {
      LoggerUtils.error(errorMessage, e, s);
      SnackbarUtils.showError(errorMessage);
    } finally {
      isLoading.value = false;
    }
  }

  /// Get lunar years in date range
  List<int> _getLunarYearsInRange(DateTime fromDate, DateTime toDate) {
    final Set<int> lunarYears = <int>{};

    DateTime currentDate = fromDate;
    while (currentDate.isBefore(toDate) || currentDate.isAtSameMomentAs(toDate)) {
      final lunarDate = LunarService.getSolarToLunar(currentDate);
      lunarYears.add(lunarDate.year);
      currentDate = currentDate.add(const Duration(days: 30));
    }

    return lunarYears.toList()..sort();
  }
}
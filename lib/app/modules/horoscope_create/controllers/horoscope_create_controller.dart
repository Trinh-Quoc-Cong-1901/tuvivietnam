import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../horoscope/controllers/horoscope_controller.dart';
import '../../../core/services/device_registration_service.dart';
import '../../../core/interfaces/form_controller_interface.dart';
import '../../../core/models/birth_hour.dart';
import '../../../core/widgets/date_picker/custom_date_picker_dialog.dart';
import '../widgets/horoscope_confirmation_dialog.dart';

enum CalendarType { solar, lunar }

class HoroscopeCreateController extends GetxController implements FormControllerInterface {
  @override
  final TextEditingController nameController = TextEditingController();
  final TextEditingController birthDateController = TextEditingController();
  @override
  final TextEditingController birthPlaceController = TextEditingController();

  final Rx<CalendarType> calendarType = CalendarType.solar.obs;
  final RxString birthTime = 'Tý sớm'.obs;
  final RxString viewYear = DateTime.now().year.toString().obs;
  final Rx<HoroscopeGender> gender = HoroscopeGender.male.obs;

  // Interface required fields
  @override
  final Rx<DateTime> selectedDate = DateTime(1990, 1, 1).obs;
  @override
  final RxBool selectedIsLunar = false.obs;
  @override
  final RxBool isEditing = true.obs; // Always in editing mode for creation
  @override
  final RxString focusedField = ''.obs;

  final List<String> timeOptions = const [
    'Tý sớm',
    'Sửu',
    'Dần',
    'Mão',
    'Thìn',
    'Tỵ',
    'Ngọ',
    'Mùi',
    'Thân',
    'Dậu',
    'Tuất',
    'Hợi',
  ];

  final List<String> yearOptions = List.generate(30, (i) => (2020 + i).toString());

  // Interface required data
  @override
  final List<String> genderOptions = ['Nam', 'Nữ'];

  // Interface implementation getters
  @override
  String get selectedGenderDisplay => gender.value == HoroscopeGender.male ? 'Nam' : 'Nữ';

  @override
  RxString get selectedViewYear => viewYear;

  @override
  bool get isViewYearEditable => true;

  @override
  BirthHour? get selectedBirthHour => BirthHour.findByName(birthTime.value);

  bool get isFormValid =>
      nameController.text.isNotEmpty &&
      birthPlaceController.text.isNotEmpty;

  @override
  void onInit() {
    super.onInit();

    // Set default birth date text to 01/01/1990
    birthDateController.text = '01/01/1990';

    // Add listeners to text controllers to make validation reactive
    nameController.addListener(() {
      update();
    });

    birthPlaceController.addListener(() {
      update();
    });

    // Register device with backend (first time only)
    _registerDeviceIfNeeded();
  }

  /// Register device với backend nếu chưa đăng ký
  Future<void> _registerDeviceIfNeeded() async {
    try {
      if (!DeviceRegistrationService.isDeviceRegistered) {
        debugPrint('🎯 First time in horoscope_create, registering device...');

        final success = await DeviceRegistrationService.registerDeviceAnonymous();
        if (success) {
          debugPrint('✅ Device registration successful from horoscope_create');
        } else {
          debugPrint('⚠️ Device registration failed from horoscope_create');
        }
      } else {
        debugPrint('ℹ️ Device already registered, skipping registration in horoscope_create');
      }
    } catch (e) {
      debugPrint('❌ Error during device registration in horoscope_create: $e');
    }
  }

  void toggleGender(HoroscopeGender value) {
    gender.value = value;
    update(['gender']);
  }

  void selectCalendar(CalendarType type) {
    calendarType.value = type;
    selectedIsLunar.value = (type == CalendarType.lunar);
    update(['calendar']);
  }

  void selectTime(String time) {
    birthTime.value = time;
    update(['time']);
  }

  void selectYear(String year) {
    viewYear.value = year;
    update(['year']);
  }

  // Interface required methods
  @override
  void updateGender(String genderStr) {
    gender.value = genderStr == 'Nam' ? HoroscopeGender.male : HoroscopeGender.female;
    update(['gender']);
  }

  @override
  void updateBirthHour(BirthHour? hour) {
    if (hour != null) {
      birthTime.value = hour.name;
      update(['time']);
    }
  }

  @override
  void updateViewYear(String year) {
    viewYear.value = year;
    update(['year']);
  }

  @override
  Future<void> selectBirthDate() async {
    final result = await Get.context?.showCustomDatePicker(
      initialDate: selectedDate.value,
      initialIsLunar: selectedIsLunar.value,
    );

    if (result == null || result.date == null) return;

    selectedDate.value = result.date!;
    selectedIsLunar.value = result.isLunar;
    calendarType.value = result.isLunar ? CalendarType.lunar : CalendarType.solar;
    birthDateController.text =
        '${result.date!.day.toString().padLeft(2, '0')}/${result.date!.month.toString().padLeft(2, '0')}/${result.date!.year}';
  }

  @override
  void setFocusedField(String field) {
    focusedField.value = field;
  }

  void createSheet() {
    // Show confirmation dialog
    _showConfirmationDialog();
  }

  void _showConfirmationDialog() {
    Get.dialog(
      HoroscopeConfirmationDialog(controller: this),
      barrierDismissible: false,
    );
  }

  @override
  void onClose() {
    nameController.dispose();
    birthDateController.dispose();
    birthPlaceController.dispose();
    super.onClose();
  }
}

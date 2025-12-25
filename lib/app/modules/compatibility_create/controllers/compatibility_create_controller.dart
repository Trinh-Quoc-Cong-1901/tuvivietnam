import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/interfaces/form_controller_interface.dart';
import '../../../core/models/birth_hour.dart';
import '../../../core/widgets/date_picker/custom_date_picker_dialog.dart';
import '../../horoscope/controllers/horoscope_controller.dart';
import '../../../core/services/horoscope_storage_service.dart';
import '../../../core/services/profile_storage_service.dart';
import '../../../core/services/compatibility_couple_storage_service.dart';
import '../../../core/services/compatibility_partner_storage_service.dart';
import '../../compatibility_couple/controllers/compatibility_couple_controller.dart';
import '../../../core/services/horoscope_api_service.dart';
import '../../../core/models/horoscope_api_models.dart';

enum CompatibilityStep { first, second }

enum CompatibilityGender { male, female }

enum CompatibilityType { couple, partner }

class CompatibilityCreateController extends GetxController
    implements FormControllerInterface {
  final name1Controller = TextEditingController();
  final name2Controller = TextEditingController();
  final birthPlace1Controller = TextEditingController();
  final birthPlace2Controller = TextEditingController();

  final Rx<DateTime> selectedDate1 = DateTime.now().obs;
  final Rx<DateTime> selectedDate2 = DateTime.now().obs;
  final RxBool selectedIsLunar1 = false.obs;
  final RxBool selectedIsLunar2 = false.obs;
  final RxString viewYear1 = DateTime.now().year.toString().obs;
  final RxString viewYear2 = DateTime.now().year.toString().obs;
  final RxString birthTime1 = 'Tý sớm'.obs;
  final RxString birthTime2 = 'Tý sớm'.obs;

  final Rx<CompatibilityStep> step = CompatibilityStep.first.obs;
  final Rx<CompatibilityGender> gender1 = CompatibilityGender.male.obs;
  final Rx<CompatibilityGender> gender2 = CompatibilityGender.female.obs;

  final RxBool canNext = false.obs;
  final RxBool canCreate = false.obs;
  final RxBool isCreatingCompatibility = false.obs;

  // Compatibility type - default to couple for backward compatibility
  final Rx<CompatibilityType> compatibilityType = CompatibilityType.couple.obs;

  // API response tracking
  final Rx<HoroscopeResponse?> person1HoroscopeResponse = Rx<HoroscopeResponse?>(null);
  final Rx<HoroscopeResponse?> person2HoroscopeResponse = Rx<HoroscopeResponse?>(null);

  HoroscopeController? _horoscopeController;
  final HoroscopeStorageService _storageService = HoroscopeStorageService.instance;
  final ProfileStorageService _profileStorageService = ProfileStorageService.instance;
  final CompatibilityCoupleStorageService _coupleStorageService =
      CompatibilityCoupleStorageService.instance;
  final CompatibilityPartnerStorageService _partnerStorageService =
      CompatibilityPartnerStorageService.instance;
  final HoroscopeApiService _apiService = HoroscopeApiService();

  @override
  RxBool get isEditing => true.obs;
  bool get isFinalStep => step.value == CompatibilityStep.second;

  @override
  void onInit() {
    super.onInit();
    _setupHoroscopeController();
    _syncViewYear();
    _prefillPersonOne();
    _resetPersonTwo();
    name1Controller.addListener(_update);
    birthPlace1Controller.addListener(_update);
    name2Controller.addListener(_update);
    birthPlace2Controller.addListener(_update);

    // Check for compatibility type from arguments
    final args = Get.arguments as Map<String, dynamic>?;
    if (args?['type'] == 'partner') {
      compatibilityType.value = CompatibilityType.partner;
    }
  }

  void setCompatibilityType(CompatibilityType type) {
    compatibilityType.value = type;
  }

  void _setupHoroscopeController() {
    if (Get.isRegistered<HoroscopeController>()) {
      _horoscopeController = Get.find<HoroscopeController>();
    }
  }

  Future<void> _prefillPersonOne() async {
    try {
      final editedProfileData = await _profileStorageService.loadProfileData();
      if (editedProfileData != null) {
        _loadPersonOneFromEditedProfile(editedProfileData);
        _update();
        return;
      }

      if (_horoscopeController?.activeSheet.value != null) {
        await _loadPersonOneFromActiveSheet(_horoscopeController!.activeSheet.value!);
        _update();
        return;
      }

      await _loadPersonOneFromStorage();
    } catch (e) {
      print('❌ Error prefill person one: $e');
    } finally {
      _update();
    }
  }

  void _loadPersonOneFromEditedProfile(Map<String, dynamic> data) {
    name1Controller.text = data['name'] ?? '';
    birthPlace1Controller.text = data['birthPlace'] ?? '';

    final gender = data['gender'] as String?;
    if (gender == 'Nam') {
      gender1.value = CompatibilityGender.male;
    } else if (gender == 'Nữ') {
      gender1.value = CompatibilityGender.female;
    }
    _syncOppositeGender();

    final birthHourName = data['birthHour'] as String?;
    birthTime1.value = _resolveBirthHourName(birthHourName) ?? birthTime1.value;

    final dateString = data['selectedDate'] as String?;
    if (dateString != null) {
      selectedDate1.value = DateTime.parse(dateString);
    }
    selectedIsLunar1.value = data['isLunar'] ?? false;
  }

  Future<void> _loadPersonOneFromActiveSheet(HoroscopeSheet sheet) async {
    try {
      final horoscopeList = await _storageService.loadHoroscopeList();
      final savedItem = horoscopeList.firstWhere(
        (item) => item.name == sheet.name,
        orElse: () => throw Exception('Horoscope not found in storage'),
      );

      name1Controller.text = sheet.name;
      birthPlace1Controller.text = savedItem.birthPlace;
      gender1.value =
          sheet.gender == HoroscopeGender.female
              ? CompatibilityGender.female
              : CompatibilityGender.male;
      _syncOppositeGender();
      birthTime1.value = _resolveBirthHourName(sheet.timeRange) ?? birthTime1.value;
      selectedDate1.value = savedItem.birthDate;
      selectedIsLunar1.value = sheet.calendarType == 'AL';
    } catch (e) {
      print('⚠️ Error loading from active sheet: $e');
      await _loadPersonOneFromStorage();
    }
  }

  Future<void> _loadPersonOneFromStorage() async {
    try {
      final horoscopeList = await _storageService.loadHoroscopeList();
      if (horoscopeList.isEmpty) return;

      horoscopeList.sort((a, b) => a.createdAt.compareTo(b.createdAt));
      final firstHoroscope = horoscopeList.first;
      name1Controller.text = firstHoroscope.name;
      birthPlace1Controller.text = firstHoroscope.birthPlace;
      gender1.value = firstHoroscope.gender == 'Nữ'
          ? CompatibilityGender.female
          : CompatibilityGender.male;
      _syncOppositeGender();
      birthTime1.value =
          _resolveBirthHourName(firstHoroscope.birthHour) ?? birthTime1.value;
      selectedDate1.value = firstHoroscope.birthDate;
      selectedIsLunar1.value = firstHoroscope.isLunar;
    } catch (e) {
      print('⚠️ Error loading person one from storage: $e');
    }
  }

  void _resetPersonTwo() {
    name2Controller.text = '';
    birthPlace2Controller.text = '';
    gender2.value = CompatibilityGender.female;
    birthTime2.value = 'Tý sớm';
    viewYear2.value = viewYear1.value;
    selectedDate2.value = DateTime(1990, 1, 1);
    selectedIsLunar2.value = false;
  }

  void _syncOppositeGender() {
    gender2.value = gender1.value == CompatibilityGender.male
        ? CompatibilityGender.female
        : CompatibilityGender.male;
  }

  void _syncViewYear() {
    viewYear2.value = viewYear1.value;
  }

  String? _resolveBirthHourName(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    final exact = BirthHour.findByName(raw);
    if (exact != null) return exact.name;
    for (final hour in BirthHour.allHours) {
      if (raw.startsWith(hour.name) || raw.contains(hour.name)) {
        return hour.name;
      }
    }
    return null;
  }

  void _update() {
    final person1Valid =
        name1Controller.text.trim().isNotEmpty &&
        birthPlace1Controller.text.trim().isNotEmpty;

    final person2Valid =
        name2Controller.text.trim().isNotEmpty &&
        birthPlace2Controller.text.trim().isNotEmpty;

    canNext.value = person1Valid;
    canCreate.value = person1Valid && person2Valid;
  }

  void nextStep() =>
      canNext.value ? step.value = CompatibilityStep.second : null;
  void backStep() => step.value = CompatibilityStep.first;

  Future<void> createCompatibility() async {
    if (!canCreate.value) return;

    try {
      isCreatingCompatibility.value = true;

      // Create horoscope inputs for both persons
      final person1Input = _createHoroscopeInput(
        name: name1Controller.text.trim(),
        gender: gender1.value,
        birthDate: selectedDate1.value,
        birthHour: birthTime1.value,
        viewYear: int.parse(viewYear1.value),
      );

      final person2Input = _createHoroscopeInput(
        name: name2Controller.text.trim(),
        gender: gender2.value,
        birthDate: selectedDate2.value,
        birthHour: birthTime2.value,
        viewYear: int.parse(viewYear2.value),
      );

      print('🚀 Creating horoscope for person 1: ${person1Input.hoTen}');
      print('🚀 Creating horoscope for person 2: ${person2Input.hoTen}');

      // Call API for both persons in parallel
      final results = await Future.wait([
        _apiService.createHoroscope(person1Input),
        _apiService.createHoroscope(person2Input),
      ]);

      person1HoroscopeResponse.value = results[0];
      person2HoroscopeResponse.value = results[1];

      print('📡 Person 1 API response: ${person1HoroscopeResponse.value?.success}');
      print('📡 Person 2 API response: ${person2HoroscopeResponse.value?.success}');

      // Check if both API calls were successful
      if (person1HoroscopeResponse.value?.success != true ||
          person2HoroscopeResponse.value?.success != true) {
        Get.snackbar(
          'Lỗi tạo lá số',
          'Không thể tạo lá số cho một hoặc cả hai người. Vui lòng thử lại.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }

      // Save data to appropriate storage based on compatibility type
      if (compatibilityType.value == CompatibilityType.couple) {
        // Save as couple data
        final data = SavedCoupleData(
          personOne: _buildSavedCouplePerson(
            name: name1Controller.text.trim(),
            birthDate: selectedDate1.value,
            isLunar: selectedIsLunar1.value,
            birthHour: birthTime1.value,
            gender: gender1.value,
            horoscopeResponse: person1HoroscopeResponse.value,
          ),
          personTwo: _buildSavedCouplePerson(
            name: name2Controller.text.trim(),
            birthDate: selectedDate2.value,
            isLunar: selectedIsLunar2.value,
            birthHour: birthTime2.value,
            gender: gender2.value,
            horoscopeResponse: person2HoroscopeResponse.value,
          ),
        );

        await _coupleStorageService.saveCoupleData(data);

        int? resultIndex;
        if (Get.isRegistered<CompatibilityCoupleController>()) {
          final controller = Get.find<CompatibilityCoupleController>();
          await controller.applySavedCoupleData(data);
          resultIndex = controller.couplesList.length - 1;
        } else {
          await _coupleStorageService.addCoupleToList(data);
          final list = await _coupleStorageService.loadCouplesList();
          resultIndex = list.isNotEmpty ? list.length - 1 : null;
        }

        Get.snackbar(
          'Thành công',
          'Đã tạo lá số tương hợp cặp đôi thành công!',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );

        Get.toNamed(
          '/compatibility-result',
          arguments: {'type': 'couple', 'index': resultIndex},
        );
      } else {
        // Save as partner data
        final data = SavedPartnerData(
          personOne: _buildSavedPartnerPerson(
            name: name1Controller.text.trim(),
            birthDate: selectedDate1.value,
            isLunar: selectedIsLunar1.value,
            birthHour: birthTime1.value,
            gender: gender1.value,
            horoscopeResponse: person1HoroscopeResponse.value,
          ),
          personTwo: _buildSavedPartnerPerson(
            name: name2Controller.text.trim(),
            birthDate: selectedDate2.value,
            isLunar: selectedIsLunar2.value,
            birthHour: birthTime2.value,
            gender: gender2.value,
            horoscopeResponse: person2HoroscopeResponse.value,
          ),
        );

        await _partnerStorageService.savePartnerData(data);

        int? resultIndex;
        if (Get.isRegistered<CompatibilityCoupleController>()) {
          final controller = Get.find<CompatibilityCoupleController>();
          await controller.applySavedPartnerData(data);
          resultIndex = controller.couplesList.length - 1;
        } else {
          await _partnerStorageService.addPartnerToList(data);
          final list = await _partnerStorageService.loadPartnersList();
          resultIndex = list.isNotEmpty ? list.length - 1 : null;
        }

        Get.snackbar(
          'Thành công',
          'Đã tạo lá số tương hợp đối tác thành công!',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );

        Get.toNamed(
          '/compatibility-result',
          arguments: {'type': 'partner', 'index': resultIndex},
        );
      }
    } catch (e) {
      print('❌ Error creating compatibility: $e');
      Get.snackbar(
        'Lỗi',
        'Có lỗi xảy ra khi tạo lá số. Vui lòng thử lại.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isCreatingCompatibility.value = false;
    }
  }

  /// Create HoroscopeInput from form data
  HoroscopeInput _createHoroscopeInput({
    required String name,
    required CompatibilityGender gender,
    required DateTime birthDate,
    required String birthHour,
    required int viewYear,
  }) {
    final genderString = gender == CompatibilityGender.male ? 'Nam' : 'Nữ';

    // Use HoroscopeApiService helper methods for time conversion
    final hour = HoroscopeApiService.getHourFromString(birthHour);
    final minute = HoroscopeApiService.getMinuteFromString(birthHour);

    // Get location based on birth year
    final location = HoroscopeApiService.getLocation(birthDate.year);

    return HoroscopeInput(
      hoTen: name,
      gioiTinh: genderString,
      namXem: viewYear,
      dlNgay: birthDate.day,
      dlThang: birthDate.month,
      dlNam: birthDate.year,
      dlGio: hour,
      dlPhut: minute,
      location: location,
    );
  }

  SavedCouplePerson _buildSavedCouplePerson({
    required String name,
    required DateTime birthDate,
    required bool isLunar,
    required String birthHour,
    required CompatibilityGender gender,
    HoroscopeResponse? horoscopeResponse,
  }) {
    final destinyInfo = _extractDestinyInfo(horoscopeResponse?.data);

    return SavedCouplePerson(
      name: name,
      destiny: destinyInfo['destiny'] ?? 'Chưa xác định',
      cungThan: destinyInfo['cungThan'] ?? 'Chưa xác định',
      birthDate: birthDate,
      isLunar: isLunar,
      birthHour: birthHour,
      gender: gender == CompatibilityGender.male ? 'Nam' : 'Nữ',
      imageUrl: horoscopeResponse?.data?.imageUrl,
      horoscopeData: horoscopeResponse?.data,
    );
  }

  SavedPartnerPerson _buildSavedPartnerPerson({
    required String name,
    required DateTime birthDate,
    required bool isLunar,
    required String birthHour,
    required CompatibilityGender gender,
    HoroscopeResponse? horoscopeResponse,
  }) {
    final destinyInfo = _extractDestinyInfo(horoscopeResponse?.data);

    return SavedPartnerPerson(
      name: name,
      destiny: destinyInfo['destiny'] ?? 'Chưa xác định',
      cungThan: destinyInfo['cungThan'] ?? 'Chưa xác định',
      birthDate: birthDate,
      isLunar: isLunar,
      birthHour: birthHour,
      gender: gender == CompatibilityGender.male ? 'Nam' : 'Nữ',
      imageUrl: horoscopeResponse?.data?.imageUrl,
      horoscopeData: horoscopeResponse?.data,
    );
  }

  /// Extract destiny and cungThan information from horoscope data
  Map<String, String?> _extractDestinyInfo(HoroscopeData? horoscopeData) {
    if (horoscopeData == null) {
      return {'destiny': null, 'cungThan': null};
    }

    String? destiny;
    String? cungThan;

    // Try to extract from inputSummary first
    if (horoscopeData.inputSummary != null) {
      destiny = horoscopeData.inputSummary?['destiny'] as String?;
      cungThan = horoscopeData.inputSummary?['cungThan'] as String?;
    }

    // If not found, try to extract from horoscopeDetails
    if (horoscopeData.horoscopeDetails != null) {
      // Check various possible field names for destiny
      destiny ??= horoscopeData.horoscopeDetails?['cung_menh'] as String?;
      destiny ??= horoscopeData.horoscopeDetails?['destiny'] as String?;
      destiny ??= horoscopeData.horoscopeDetails?['primary_star'] as String?;
      destiny ??= horoscopeData.horoscopeDetails?['menh_chu'] as String?;

      // Check various possible field names for cungThan
      cungThan ??= horoscopeData.horoscopeDetails?['cung_than'] as String?;
      cungThan ??= horoscopeData.horoscopeDetails?['than_chu'] as String?;
      cungThan ??= horoscopeData.horoscopeDetails?['body_palace'] as String?;

      // If horoscopeDetails contains nested structures, try to navigate deeper
      final details = horoscopeData.horoscopeDetails;
      if (details?['palaces'] is Map) {
        final palaces = details?['palaces'] as Map<String, dynamic>?;

        // Try to find Mệnh palace
        final menhPalace = palaces?['menh'] ?? palaces?['Mệnh'] ?? palaces?['MỆNH'];
        if (menhPalace is Map) {
          final menhData = menhPalace as Map<String, dynamic>;
          destiny ??= menhData['main_star'] as String?;
          destiny ??= menhData['primary_star'] as String?;
          destiny ??= menhData['chu_tinh'] as String?;
        }

        // Try to find Thân palace
        final thanPalace = palaces?['than'] ?? palaces?['Thân'] ?? palaces?['THÂN'];
        if (thanPalace is Map) {
          final thanData = thanPalace as Map<String, dynamic>;
          cungThan ??= thanData['main_star'] as String?;
          cungThan ??= thanData['primary_star'] as String?;
          cungThan ??= thanData['chu_tinh'] as String?;
        }
      }
    }

    return {
      'destiny': destiny,
      'cungThan': cungThan,
    };
  }

  @override
  TextEditingController get nameController =>
      isFinalStep ? name2Controller : name1Controller;
  @override
  TextEditingController get birthPlaceController =>
      isFinalStep ? birthPlace2Controller : birthPlace1Controller;
  @override
  Rx<DateTime> get selectedDate =>
      isFinalStep ? selectedDate2 : selectedDate1;
  @override
  RxBool get selectedIsLunar =>
      isFinalStep ? selectedIsLunar2 : selectedIsLunar1;
  @override
  String get selectedGenderDisplay =>
      (isFinalStep ? gender2.value : gender1.value) == CompatibilityGender.male
      ? 'Nam'
      : 'Nữ';
  @override
  BirthHour? get selectedBirthHour => BirthHour.findByName(
      isFinalStep ? birthTime2.value : birthTime1.value,
    );

  @override
  Future<void> selectBirthDate() async {
    final result = await Get.context?.showCustomDatePicker(
      initialDate: selectedDate.value,
      initialIsLunar: selectedIsLunar.value,
    );
    if (result?.date == null) return;
    selectedDate.value = result!.date!;
    selectedIsLunar.value = result.isLunar;
  }

  @override
  void updateGender(String g) {
    final gender = g == 'Nam'
        ? CompatibilityGender.male
        : CompatibilityGender.female;
    if (isFinalStep) {
      gender2.value = gender;
    } else {
      gender1.value = gender;
      _syncOppositeGender();
    }
  }

  @override
  void updateBirthHour(BirthHour? hour) {
    if (isFinalStep) {
      birthTime2.value = hour?.name ?? birthTime2.value;
    } else {
      birthTime1.value = hour?.name ?? birthTime1.value;
    }
  }
  @override
  void updateViewYear(String year) {
    if (isFinalStep) return;
    viewYear1.value = year;
    _syncViewYear();
  }

  @override
  bool get isViewYearEditable => !isFinalStep;
  @override
  void setFocusedField(String field) {}
  @override
  RxString get focusedField => ''.obs;
  @override
  RxString get selectedViewYear => isFinalStep ? viewYear2 : viewYear1;
  @override
  List<String> get genderOptions => ['Nam', 'Nữ'];

  @override
  void onClose() {
    name1Controller.dispose();
    name2Controller.dispose();
    birthPlace1Controller.dispose();
    birthPlace2Controller.dispose();
    super.onClose();
  }
}

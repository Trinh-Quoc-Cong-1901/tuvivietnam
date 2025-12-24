import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/widgets/date_picker/custom_date_picker_dialog.dart';
import '../../../core/models/birth_hour.dart';
import '../../../core/interfaces/form_controller_interface.dart';
import '../../horoscope/controllers/horoscope_controller.dart';
import '../../../core/services/horoscope_storage_service.dart';
import '../../../core/services/profile_storage_service.dart';
import '../../../modules/profile/controllers/profile_controller.dart';

/// Profile Details Controller
/// Controller cho màn hình chi tiết thông tin cá nhân
class ProfileDetailsController extends GetxController implements FormControllerInterface {
  // User information
  @override
  final nameController = TextEditingController();
  final birthDateController = TextEditingController();
  @override
  final birthPlaceController = TextEditingController();

  // Horoscope controller reference
  HoroscopeController? _horoscopeController;
  final HoroscopeStorageService _storageService = HoroscopeStorageService.instance;
  final ProfileStorageService _profileStorageService = ProfileStorageService.instance;

  // Observable fields
  final selectedGender = 'Nữ'.obs;
  final _selectedBirthHour = Rx<BirthHour?>(null);
  @override
  final selectedViewYear = '2025'.obs;
  @override
  final selectedDate = DateTime(2002, 6, 3).obs;
  @override
  final selectedIsLunar = false.obs;
  @override
  final isEditing = false.obs;
  @override
  final focusedField = ''.obs;

  // Data lists
  @override
  final List<String> genderOptions = ['Nam', 'Nữ'];
  final List<String> viewYearOptions = List.generate(2100 - DateTime.now().year + 1, (index) => (DateTime.now().year + index).toString());

  // Interface implementation getters
  @override
  String get selectedGenderDisplay => selectedGender.value;

  @override
  bool get isViewYearEditable => true;

  @override
  BirthHour? get selectedBirthHour => _selectedBirthHour.value;

  @override
  void onInit() {
    super.onInit();
    _setupHoroscopeController();
    loadUserData();
  }

  /// Setup horoscope controller connection
  void _setupHoroscopeController() {
    if (Get.isRegistered<HoroscopeController>()) {
      _horoscopeController = Get.find<HoroscopeController>();
    }
  }

  @override
  void onClose() {
    nameController.dispose();
    birthDateController.dispose();
    birthPlaceController.dispose();
    super.onClose();
  }

  /// Load user data - prioritize edited profile data, fallback to original horoscope data
  /// Tải dữ liệu người dùng - ưu tiên dữ liệu đã chỉnh sửa, fallback về dữ liệu gốc
  Future<void> loadUserData() async {
    try {
      // First, try to load edited profile data
      final editedProfileData = await _profileStorageService.loadProfileData();
      if (editedProfileData != null) {
        await _loadFromEditedProfile(editedProfileData);
        return;
      }

      // If no edited data, load from original horoscope data
      if (_horoscopeController?.activeSheet.value != null) {
        await _loadFromActiveSheet(_horoscopeController!.activeSheet.value!);
      } else {
        // If no active sheet, try to load from storage
        await _loadFromStorage();
      }
    } catch (e) {
      print('❌ Error loading user data: $e');
      _loadDefaultData(); // Fallback to default data
    }
  }

  /// Load data from edited profile storage
  Future<void> _loadFromEditedProfile(Map<String, dynamic> data) async {
    try {
      nameController.text = data['name'] ?? '';
      birthDateController.text = data['birthDate'] ?? '';
      birthPlaceController.text = data['birthPlace'] ?? '';
      selectedGender.value = data['gender'] ?? 'Nữ';
      selectedViewYear.value = data['viewYear'] ?? '2025';

      // Parse birth hour
      final birthHourName = data['birthHour'] as String?;
      _selectedBirthHour.value = birthHourName != null
        ? BirthHour.findByName(birthHourName) ?? BirthHour.findByName('Tý sớm')
        : BirthHour.findByName('Tý sớm');

      // Parse date
      final dateString = data['selectedDate'] as String?;
      if (dateString != null) {
        selectedDate.value = DateTime.parse(dateString);
      }

      selectedIsLunar.value = data['isLunar'] ?? false;

      print('✅ Loaded data from edited profile storage');
    } catch (e) {
      print('⚠️ Error loading from edited profile: $e');
      throw e;
    }
  }

  /// Load data from active horoscope sheet
  Future<void> _loadFromActiveSheet(HoroscopeSheet sheet) async {
    try {
      // Load additional data from storage service
      final horoscopeList = await _storageService.loadHoroscopeList();
      final savedItem = horoscopeList.firstWhere(
        (item) => item.name == sheet.name,
        orElse: () => throw Exception('Horoscope not found in storage'),
      );

      // Set form data from active sheet and storage
      nameController.text = sheet.name;
      birthDateController.text = sheet.birthDate; // Already formatted as dd/MM/yyyy
      birthPlaceController.text = savedItem.birthPlace;

      // Set gender
      selectedGender.value = sheet.gender == HoroscopeGender.female ? 'Nữ' : 'Nam';

      // Set birth hour
      _selectedBirthHour.value = BirthHour.findByName(sheet.timeRange) ?? BirthHour.findByName('Tý sớm');

      // Set view year
      selectedViewYear.value = savedItem.viewYear;

      // Parse birth date for date picker
      selectedDate.value = _parseBirthDate(sheet.birthDate);
      selectedIsLunar.value = sheet.calendarType == 'AL';

      print('✅ Loaded data from active sheet: ${sheet.name}');
    } catch (e) {
      print('⚠️ Error loading from active sheet: $e');
      await _loadFromStorage(); // Try storage as fallback
    }
  }

  /// Load first horoscope from storage if active sheet is not available
  Future<void> _loadFromStorage() async {
    try {
      final horoscopeList = await _storageService.loadHoroscopeList();
      if (horoscopeList.isNotEmpty) {
        // Sort by createdAt to get the first one
        horoscopeList.sort((a, b) => a.createdAt.compareTo(b.createdAt));
        final firstHoroscope = horoscopeList.first;

        nameController.text = firstHoroscope.name;
        birthDateController.text = '${firstHoroscope.birthDate.day.toString().padLeft(2, '0')}/${firstHoroscope.birthDate.month.toString().padLeft(2, '0')}/${firstHoroscope.birthDate.year}';
        birthPlaceController.text = firstHoroscope.birthPlace;
        selectedGender.value = firstHoroscope.gender;
        _selectedBirthHour.value = BirthHour.findByName(firstHoroscope.birthHour) ?? BirthHour.findByName('Tý sớm');
        selectedViewYear.value = firstHoroscope.viewYear;
        selectedDate.value = firstHoroscope.birthDate;
        selectedIsLunar.value = firstHoroscope.isLunar;

        print('✅ Loaded data from storage: ${firstHoroscope.name}');
      } else {
        print('⚠️ No horoscopes found in storage, using default data');
        _loadDefaultData();
      }
    } catch (e) {
      print('❌ Error loading from storage: $e');
      _loadDefaultData();
    }
  }

  /// Load default fallback data
  void _loadDefaultData() {
    nameController.text = 'Nguyễn Thùy Trang';
    birthDateController.text = '03/06/2002';
    birthPlaceController.text = 'Phú Thọ';
    selectedGender.value = 'Nữ';
    _selectedBirthHour.value = BirthHour.findByName('Tý sớm');
    selectedViewYear.value = '2025';
    selectedDate.value = DateTime(2002, 6, 3);
    selectedIsLunar.value = false;
    print('✅ Loaded default fallback data');
  }

  /// Parse birth date string (dd/MM/yyyy) to DateTime
  DateTime _parseBirthDate(String birthDateString) {
    try {
      final parts = birthDateString.split('/');
      if (parts.length == 3) {
        final day = int.parse(parts[0]);
        final month = int.parse(parts[1]);
        final year = int.parse(parts[2]);
        return DateTime(year, month, day);
      }
    } catch (e) {
      print('⚠️ Error parsing birth date: $e');
    }
    return DateTime.now(); // Fallback
  }

  /// Select birth date
  /// Chọn ngày sinh
  @override
  Future<void> selectBirthDate() async {
    final result = await Get.context?.showCustomDatePicker(
      initialDate: selectedDate.value,
      initialIsLunar: selectedIsLunar.value,
    );

    if (result == null || result.date == null) return;

    selectedDate.value = result.date!;
    selectedIsLunar.value = result.isLunar;
    birthDateController.text =
        '${result.date!.day.toString().padLeft(2, '0')}/${result.date!.month.toString().padLeft(2, '0')}/${result.date!.year}';
  }

  /// Update gender
  /// Cập nhật giới tính
  @override
  void updateGender(String gender) {
    selectedGender.value = gender;
  }

  /// Update birth hour
  /// Cập nhật giờ sinh
  @override
  void updateBirthHour(BirthHour? hour) {
    _selectedBirthHour.value = hour;
  }

  /// Update view year
  /// Cập nhật năm xem
  @override
  void updateViewYear(String year) {
    selectedViewYear.value = year;
  }

  /// Toggle editing mode
  /// Chuyển đổi chế độ chỉnh sửa
  void toggleEditMode() {
    isEditing.value = !isEditing.value;
    if (!isEditing.value) {
      focusedField.value = ''; // Clear focus when exit editing mode
    }
  }

  /// Set focused field
  /// Thiết lập trường đang được focus
  @override
  void setFocusedField(String field) {
    focusedField.value = field;
  }

  /// Save profile to separate storage (KHÔNG ảnh hưởng đến _buildActiveSheetCard)
  /// Lưu thông tin profile vào storage riêng
  Future<void> saveProfile() async {
    try {
      // Save to profile storage (separate from horoscope storage)
      await _saveToProfileStorage();

      // Notify ProfileController to update userName
      await _notifyProfileController();

      // DO NOT touch horoscope storage - keep _buildActiveSheetCard fixed
      // _buildActiveSheetCard will ALWAYS show original horoscope data

      isEditing.value = false; // Tắt chế độ edit sau khi lưu
      focusedField.value = ''; // Clear focus when save

      Get.snackbar(
        'Thành công',
        'Đã cập nhật thông tin cá nhân!',
        snackPosition: SnackPosition.TOP,
      );
    } catch (e) {
      print('❌ Error saving profile: $e');
      Get.snackbar(
        'Lỗi',
        'Không thể lưu thông tin. Vui lòng thử lại!',
        snackPosition: SnackPosition.TOP,
      );
    }
  }

  /// Save edited data to profile storage (separate from horoscope storage)
  Future<void> _saveToProfileStorage() async {
    final profileData = {
      'name': nameController.text.trim(),
      'birthDate': birthDateController.text.trim(),
      'birthPlace': birthPlaceController.text.trim(),
      'gender': selectedGender.value,
      'viewYear': selectedViewYear.value,
      'birthHour': selectedBirthHour?.name,
      'selectedDate': selectedDate.value.toIso8601String(),
      'isLunar': selectedIsLunar.value,
      'lastModified': DateTime.now().toIso8601String(),
    };

    await _profileStorageService.saveProfileData(profileData);
    print('✅ Profile data saved to separate storage - horoscope data unchanged');
  }

  /// Notify ProfileController to refresh userName
  Future<void> _notifyProfileController() async {
    try {
      if (Get.isRegistered<ProfileController>()) {
        final profileController = Get.find<ProfileController>();
        await profileController.refreshUserName();
        print('✅ ProfileController notified to update userName');
      }
    } catch (e) {
      print('⚠️ Could not notify ProfileController: $e');
      // Non-critical error, don't throw
    }
  }

  // NOTE: Removed _updateHoroscopeInStorage() to keep _buildActiveSheetCard fixed
  // Profile edits now save to separate ProfileStorageService only

  /// Go back
  /// Quay lại
  void goBack() {
    Get.back();
  }
}

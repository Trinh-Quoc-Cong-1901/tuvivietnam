import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/widgets/date_picker/custom_date_picker_dialog.dart';
import '../../../core/models/birth_hour.dart';
import '../../../core/interfaces/form_controller_interface.dart';

/// Profile Details Controller
/// Controller cho màn hình chi tiết thông tin cá nhân
class ProfileDetailsController extends GetxController implements FormControllerInterface {
  // User information
  @override
  final nameController = TextEditingController();
  final birthDateController = TextEditingController();
  @override
  final birthPlaceController = TextEditingController();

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
  BirthHour? get selectedBirthHour => _selectedBirthHour.value;

  @override
  void onInit() {
    super.onInit();
    loadUserData();
  }

  @override
  void onClose() {
    nameController.dispose();
    birthDateController.dispose();
    birthPlaceController.dispose();
    super.onClose();
  }

  /// Load user data
  /// Tải dữ liệu người dùng
  void loadUserData() {
    nameController.text = 'Nguyễn Thùy Trang';
    birthDateController.text = '03/06/2002';
    birthPlaceController.text = 'Phú Thọ';
    selectedGender.value = 'Nữ';
    _selectedBirthHour.value = BirthHour.findByName('Tý sớm');
    selectedViewYear.value = '2025';
    selectedDate.value = DateTime(2002, 6, 3);
    selectedIsLunar.value = false;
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

  /// Save profile
  /// Lưu thông tin profile
  void saveProfile() {
    // TODO: Implement save logic
    isEditing.value = false; // Tắt chế độ edit sau khi lưu
    focusedField.value = ''; // Clear focus when save
    Get.snackbar(
      'Thành công',
      'Đã cập nhật thông tin cá nhân!',
      snackPosition: SnackPosition.TOP,
    );
  }

  /// Go back
  /// Quay lại
  void goBack() {
    Get.back();
  }
}

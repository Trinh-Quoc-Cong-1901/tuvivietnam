import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/interfaces/form_controller_interface.dart';
import '../../../core/models/birth_hour.dart';
import '../../../core/widgets/date_picker/custom_date_picker_dialog.dart';

enum CompatibilityStep { first, second }

enum CompatibilityGender { male, female }

class CompatibilityCreateController extends GetxController
    implements FormControllerInterface {
  final name1Controller = TextEditingController();
  final name2Controller = TextEditingController();
  final birthPlace1Controller = TextEditingController();
  final birthPlace2Controller = TextEditingController();

  final Rx<DateTime> selectedDate = DateTime.now().obs;
  final RxBool selectedIsLunar = false.obs;
  final RxString viewYear = '2025'.obs;
  final RxString birthTime = 'Tý sớm'.obs;

  final Rx<CompatibilityStep> step = CompatibilityStep.first.obs;
  final Rx<CompatibilityGender> gender1 = CompatibilityGender.male.obs;
  final Rx<CompatibilityGender> gender2 = CompatibilityGender.female.obs;

  final RxBool canNext = false.obs;
  final RxBool canCreate = false.obs;

  @override
  RxBool get isEditing => true.obs;
  bool get isFinalStep => step.value == CompatibilityStep.second;

  @override
  void onInit() {
    super.onInit();
    name1Controller.addListener(_update);
    birthPlace1Controller.addListener(_update);
    name2Controller.addListener(_update);
    birthPlace2Controller.addListener(_update);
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

  void createCompatibility() {
    Get.toNamed('/compatibility-result');
  }

  @override
  TextEditingController get nameController =>
      isFinalStep ? name2Controller : name1Controller;
  @override
  TextEditingController get birthPlaceController =>
      isFinalStep ? birthPlace2Controller : birthPlace1Controller;
  @override
  String get selectedGenderDisplay =>
      (isFinalStep ? gender2.value : gender1.value) == CompatibilityGender.male
      ? 'Nam'
      : 'Nữ';
  @override
  BirthHour? get selectedBirthHour => BirthHour.findByName(birthTime.value);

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
    isFinalStep ? gender2.value = gender : gender1.value = gender;
  }

  @override
  void updateBirthHour(BirthHour? hour) =>
      birthTime.value = hour?.name ?? birthTime.value;
  @override
  void updateViewYear(String year) => viewYear.value = year;
  @override
  void setFocusedField(String field) {}
  @override
  RxString get focusedField => ''.obs;
  @override
  RxString get selectedViewYear => viewYear;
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

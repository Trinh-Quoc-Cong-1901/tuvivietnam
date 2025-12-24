import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/birth_hour.dart';

/// Abstract interface for form controllers used by ProfileDetailsFields widget
abstract class FormControllerInterface {
  // Text controllers
  TextEditingController get nameController;
  TextEditingController get birthPlaceController;

  // Observable fields for form state
  RxBool get isEditing =>
      false.obs; // Optional - defaults to false (always editable)
  RxString get focusedField => ''.obs; // Optional - defaults to empty

  // Observable fields for form data
  Rx<DateTime> get selectedDate;
  RxBool get selectedIsLunar;
  RxString get selectedViewYear;

  // Gender related
  List<String> get genderOptions;
  String get selectedGenderDisplay; // Display string for current gender

  // Birth hour related
  BirthHour? get selectedBirthHour;

  // Methods
  void updateGender(String gender);
  void updateBirthHour(BirthHour? hour);
  void updateViewYear(String year);
  Future<void> selectBirthDate();

  // Optional methods with default implementations
  void setFocusedField(String field) {
    // Default implementation for optional focused field tracking
    focusedField.value = field;
  }

  bool get isViewYearEditable => true;
}

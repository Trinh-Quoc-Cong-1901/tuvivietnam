import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../interfaces/form_controller_interface.dart';
import '../constants/app_colors.dart';
import '../widgets/birth_hour_dropdown.dart';
import '../widgets/year_dropdown.dart';
import '../models/birth_hour.dart';
import '../../utils/lunar_service.dart' as lunar;
import 'form_fields_section.dart';

/// Profile form fields only (no app bar, no save button).
/// Can be used with any controller that implements FormControllerInterface.
class ProfileDetailsFields extends StatelessWidget {
  final FormControllerInterface controller;
  final String? nameLabel;

  const ProfileDetailsFields({
    super.key,
    required this.controller,
    this.nameLabel,
  });

  TextStyle get _labelTextStyle => TextStyle(
    fontSize: 16.sp,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
  );

  TextStyle get _textFieldTextStyle => TextStyle(
    color: AppColors.textPrimary,
    fontSize: 16.sp,
    fontWeight: FontWeight.w400,
  );

  InputDecoration _buildTextFieldDecoration(String hintText, String fieldName) {
    final isFocused =
        controller.focusedField.value == fieldName &&
        controller.isEditing.value;
    return InputDecoration(
      hintText: hintText,
      hintStyle: TextStyle(color: const Color(0xFFBBBBBB), fontSize: 16.sp),
      filled: true,
      fillColor: Colors.white,
      contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: BorderSide(
          color: isFocused ? AppColors.primary : const Color(0xFFD9D9D9),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: BorderSide(
          color: isFocused ? AppColors.primary : const Color(0xFFD9D9D9),
        ),
      ),
      disabledBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
        borderSide: BorderSide(color: Color(0xFFD9D9D9)),
      ),
      focusedBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
        borderSide: BorderSide(color: AppColors.primary),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FormFieldsSection(
      children: [
        _buildNameField(),
        SizedBox(height: 20.h),
        _buildBirthDateField(),
        SizedBox(height: 20.h),
        _buildBirthTimeSection(),
        SizedBox(height: 20.h),
        _buildGenderSection(),
        SizedBox(height: 20.h),
        _buildBirthPlaceField(),
        SizedBox(height: 24.h),
      ],
    );
  }

  Widget _buildNameField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /*Text('Họ tên', style: _labelTextStyle),
        SizedBox(height: 8.h),*/
        Text(nameLabel ?? 'Họ tên', style: _labelTextStyle),
        SizedBox(height: 8.h),
        Container(
          margin: EdgeInsets.only(top: 2.h),
          child: Obx(
            () => Container(
              decoration:
                  (controller.focusedField.value == 'name' &&
                      controller.isEditing.value)
                  ? BoxDecoration(
                      borderRadius: BorderRadius.circular(16.r),
                      border: Border.all(
                        color: AppColors.primary.withValues(alpha: 0.4),
                        width: 2.w,
                      ),
                    )
                  : null,
              padding:
                  (controller.focusedField.value == 'name' &&
                      controller.isEditing.value)
                  ? EdgeInsets.all(2.w)
                  : null,
              child: TextField(
                controller: controller.nameController,
                enabled: controller.isEditing.value,
                style: _textFieldTextStyle,
                decoration: _buildTextFieldDecoration(
                  'Nhập tên của bạn',
                  'name',
                ),
                onTap: () {
                  if (controller.isEditing.value) {
                    controller.setFocusedField('name');
                  }
                },
                onChanged: (value) {
                  controller.setFocusedField('name');
                },
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBirthDateField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Ngày sinh', style: _labelTextStyle),
        SizedBox(height: 8.h),
        Container(
          margin: EdgeInsets.only(top: 2.h),
          child: Obx(
            () => Container(
              decoration:
                  (controller.focusedField.value == 'birthDate' &&
                      controller.isEditing.value)
                  ? BoxDecoration(
                      borderRadius: BorderRadius.circular(16.r),
                      border: Border.all(
                        color: AppColors.primary.withValues(alpha: 0.4),
                        width: 2.w,
                      ),
                    )
                  : null,
              padding:
                  (controller.focusedField.value == 'birthDate' &&
                      controller.isEditing.value)
                  ? EdgeInsets.all(2.w)
                  : null,
              child: GestureDetector(
                onTap: () {
                  if (controller.isEditing.value) {
                    controller.setFocusedField('birthDate');
                    controller.selectBirthDate();
                  }
                },
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 12.h,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(
                      color:
                          (controller.focusedField.value == 'birthDate' &&
                              controller.isEditing.value)
                          ? AppColors.primary
                          : const Color(0xFFD9D9D9),
                    ),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          _displayBirthDate,
                          style: TextStyle(
                            fontSize: 16.sp,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      Text(
                        controller.selectedIsLunar.value
                            ? 'Âm lịch'
                            : 'Dương lịch',
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      SizedBox(width: 6.w),
                      Container(
                        height: 22.h,
                        width: 1.w,
                        color: const Color(0xFF8C8C8C),
                      ),
                      SizedBox(width: 6.w),
                      Image.asset(
                        'assets/icons/calendar.png',
                        width: 20.w,
                        height: 20.w,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  String get _displayBirthDate {
    final date = controller.selectedDate.value;
    if (controller.selectedIsLunar.value) {
      final lunarDate = lunar.LunarService.getSolarToLunar(date);
      return '${lunarDate.day.toString().padLeft(2, '0')}/${lunarDate.month.toString().padLeft(2, '0')}/${lunarDate.year}';
    }
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  Widget _buildBirthTimeSection() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Giờ sinh', style: _labelTextStyle),
              SizedBox(height: 8.h),
              Container(
                margin: EdgeInsets.only(top: 2.h),
                child: Obx(
                  () => Container(
                    decoration:
                        (controller.focusedField.value == 'birthHour' &&
                            controller.isEditing.value)
                        ? BoxDecoration(
                            borderRadius: BorderRadius.circular(16.r),
                            border: Border.all(
                              color: AppColors.primary.withValues(alpha: 0.4),
                              width: 2.w,
                            ),
                          )
                        : null,
                    padding:
                        (controller.focusedField.value == 'birthHour' &&
                            controller.isEditing.value)
                        ? EdgeInsets.all(2.w)
                        : null,
                    child: BirthHourDropdown(
                      selectedHour: controller.selectedBirthHour,
                      enabled: controller.isEditing.value,
                      showHeader: false,
                      isFocused:
                          controller.focusedField.value == 'birthHour' &&
                          controller.isEditing.value,
                      onTap: () {
                        if (controller.isEditing.value) {
                          controller.setFocusedField('birthHour');
                        }
                      },
                      onChanged: (BirthHour? hour) {
                        if (controller.isEditing.value) {
                          controller.updateBirthHour(hour);
                        }
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(width: 16.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Năm xem', style: _labelTextStyle),
              SizedBox(height: 8.h),
              Container(
                margin: EdgeInsets.only(top: 2.h),
                child: Obx(
                  () => Container(
                    decoration:
                        (controller.focusedField.value == 'viewYear' &&
                            controller.isEditing.value)
                        ? BoxDecoration(
                            borderRadius: BorderRadius.circular(16.r),
                            border: Border.all(
                              color: AppColors.primary.withValues(alpha: 0.4),
                              width: 2.w,
                            ),
                          )
                        : null,
                    padding:
                        (controller.focusedField.value == 'viewYear' &&
                            controller.isEditing.value)
                        ? EdgeInsets.all(2.w)
                        : null,
                    child: YearDropdown(
                      selectedYear: controller.selectedViewYear.value,
                      enabled:
                          controller.isEditing.value &&
                          controller.isViewYearEditable,
                      showHeader: false,
                      isFocused:
                          controller.focusedField.value == 'viewYear' &&
                          controller.isEditing.value,
                      onTap: () {
                        if (controller.isEditing.value &&
                            controller.isViewYearEditable) {
                          controller.setFocusedField('viewYear');
                        }
                      },
                      onChanged: (String? year) {
                        if (controller.isEditing.value &&
                            controller.isViewYearEditable &&
                            year != null) {
                          controller.updateViewYear(year);
                        }
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildGenderSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Giới tính', style: _labelTextStyle),
        SizedBox(height: 8.h),
        Obx(
          () => Row(
            children: controller.genderOptions.map((gender) {
              final isSelected = controller.selectedGenderDisplay == gender;
              return GestureDetector(
                onTap: controller.isEditing.value
                    ? () => controller.updateGender(gender)
                    : null,
                child: Container(
                  margin: EdgeInsets.only(right: 24.w),
                  child: Row(
                    children: [
                      Container(
                        width: 20.w,
                        height: 20.w,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.primary,
                            width: 1.w,
                          ),
                        ),
                        child: isSelected
                            ? Center(
                                child: Container(
                                  width: 8.w,
                                  height: 8.w,
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: AppColors.primary,
                                  ),
                                ),
                              )
                            : null,
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        gender,
                        style: TextStyle(
                          fontSize: 16.sp,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildBirthPlaceField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Nơi sinh', style: _labelTextStyle),
        SizedBox(height: 8.h),
        Container(
          margin: EdgeInsets.only(top: 2.h),
          child: Obx(
            () => Container(
              decoration:
                  (controller.focusedField.value == 'birthPlace' &&
                      controller.isEditing.value)
                  ? BoxDecoration(
                      borderRadius: BorderRadius.circular(16.r),
                      border: Border.all(
                        color: AppColors.primary.withValues(alpha: 0.4),
                        width: 2.w,
                      ),
                    )
                  : null,
              padding:
                  (controller.focusedField.value == 'birthPlace' &&
                      controller.isEditing.value)
                  ? EdgeInsets.all(2.w)
                  : null,
              child: TextField(
                controller: controller.birthPlaceController,
                enabled: controller.isEditing.value,
                style: _textFieldTextStyle,
                decoration: _buildTextFieldDecoration(
                  'Nhập nơi sinh',
                  'birthPlace',
                ),
                onTap: () {
                  if (controller.isEditing.value) {
                    controller.setFocusedField('birthPlace');
                  }
                },
                onChanged: (value) {
                  controller.setFocusedField('birthPlace');
                },
              ),
            ),
          ),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../controllers/profile_details_controller.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/custom_back_button.dart';
import '../../../core/widgets/birth_hour_dropdown.dart';
import '../../../core/widgets/year_dropdown.dart';
import '../../../core/models/birth_hour.dart';
import '../../../utils/lunar_service.dart' as lunar;

class ProfileDetailsView extends GetView<ProfileDetailsController> {
  const ProfileDetailsView({super.key});

  /// Common label text style
  TextStyle get _labelTextStyle => TextStyle(
    fontSize: 16.sp,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
  );

  /// Common text field text style
  TextStyle get _textFieldTextStyle => TextStyle(
    color: AppColors.textPrimary,
    fontSize: 16.sp,
    fontWeight: FontWeight.w400,
  );

  /// Common dropdown text style
  TextStyle get _dropdownTextStyle => TextStyle(
    color: AppColors.textPrimary,
    fontSize: 16.sp,
    fontWeight: FontWeight.w400,
  );

  /// Common text field decoration
  InputDecoration _buildTextFieldDecoration(String hintText, String fieldName) {
    final isFocused = controller.focusedField.value == fieldName && controller.isEditing.value;
    return InputDecoration(
      hintText: hintText,
      hintStyle: TextStyle(
        color: Color(0xFFBBBBBB),
        fontSize: 16.sp,
      ),
      filled: true,
      fillColor: Colors.white,
      contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: BorderSide(
          color: isFocused ? AppColors.primary : Color(0xFFD9D9D9)
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: BorderSide(
          color: isFocused ? AppColors.primary : Color(0xFFD9D9D9)
        ),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: BorderSide(color: Color(0xFFD9D9D9)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: BorderSide(color: AppColors.primary),
      ),
    );
  }

  /// Common dropdown decoration
  InputDecoration _buildDropdownDecoration(String fieldName) {
    final isFocused = controller.focusedField.value == fieldName && controller.isEditing.value;
    return InputDecoration(
      filled: true,
      fillColor: Colors.white,
      contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: BorderSide(
          color: isFocused ? AppColors.primary : Color(0xFFD9D9D9)
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: BorderSide(
          color: isFocused ? AppColors.primary : Color(0xFFD9D9D9)
        ),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: BorderSide(color: Color(0xFFD9D9D9)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: BorderSide(color: AppColors.primary),
      ),
    );
  }

  /// Build common dropdown
  Widget _buildDropdown({
    required String initialValue,
    required List<String> options,
    required Function(String?) onChanged,
    required String fieldName,
  }) {
    return Obx(() => Container(
      decoration: (controller.focusedField.value == fieldName && controller.isEditing.value)
          ? BoxDecoration(
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.4),
                width: 2.w,
              ),
            )
          : null,
      padding: (controller.focusedField.value == fieldName && controller.isEditing.value)
          ? EdgeInsets.all(2.w)
          : null,
      child: IgnorePointer(
        ignoring: !controller.isEditing.value,
        child: DropdownButtonFormField<String>(
          initialValue: initialValue,
          decoration: _buildDropdownDecoration(fieldName),
          style: _dropdownTextStyle,
          icon: Icon(
            Icons.keyboard_arrow_down,
            color: AppColors.textPrimary,
            size: 20.sp,
          ),
          items: options.map((String value) {
            return DropdownMenuItem<String>(
              value: value,
              child: Text(
                value,
                style: _dropdownTextStyle,
              ),
            );
          }).toList(),
          onChanged: (value) {
            onChanged(value);
          },
          onTap: () {
            if (controller.isEditing.value) {
              controller.setFocusedField(fieldName);
            }
          },
        ),
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAppBar(),
      body: GestureDetector(
        onTap: () {
          // Clear focus when tap outside
          controller.setFocusedField('');
        },
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(24.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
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
                ),
              ),
            ),
            _buildSaveButton(),
          ],
        ),
      ),
    );
  }

  /// Build app bar
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      leadingWidth: 80.w,
      leading: Container(
        margin: EdgeInsets.only(left: 24.w),
        alignment: Alignment.centerLeft,
        child: CustomBackButton(
          onTap: controller.goBack,
        ),
      ),
      title: Text(
        'Thông Tin Cá Nhân',
        style: TextStyle(
          fontSize: 18.sp,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
      ),
      centerTitle: true,
      actions: [
        Obx(() => !controller.isEditing.value
            ? GestureDetector(
                onTap: controller.toggleEditMode,
                child: Container(
                  margin: EdgeInsets.only(right: 24.w),
                  padding: EdgeInsets.all(6.w),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: Color(0xFFD0D5DD),
                      width: 1.w,
                    ),
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8.r),
                  ),

                  child: Image.asset(
                    'assets/icons/edit.png',
                    width: 20.w,
                    height: 20.w,
                  ),
                ),
              )
            : SizedBox.shrink()),
      ],
    );
  }

  /// Build name field
  Widget _buildNameField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Tên của tôi',
          style: _labelTextStyle,
        ),
        SizedBox(height: 8.h),
        Container(
          margin: EdgeInsets.only(top: 2.h),
          child: Obx(() => Container(
            decoration: (controller.focusedField.value == 'name' && controller.isEditing.value)
                ? BoxDecoration(
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.4),
                      width: 2.w,
                    ),
                  )
                : null,
            padding: (controller.focusedField.value == 'name' && controller.isEditing.value)
                ? EdgeInsets.all(2.w)
                : null,
            child: TextField(
              controller: controller.nameController,
              enabled: controller.isEditing.value,
              style: _textFieldTextStyle,
              decoration: _buildTextFieldDecoration('Nhập tên của bạn', 'name'),
              onTap: () {
                if (controller.isEditing.value) {
                  controller.setFocusedField('name');
                }
              },
              onChanged: (value) {
                controller.setFocusedField('name');
              },
            ),
          )),
        ),
      ],    );

  }   

  /// Build birth date field
  Widget _buildBirthDateField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Ngày sinh',
          style: _labelTextStyle,
        ),
        SizedBox(height: 8.h),
        Container(
          margin: EdgeInsets.only(top: 2.h),
          child: Obx(() => Container(
            decoration: (controller.focusedField.value == 'birthDate' && controller.isEditing.value)
                ? BoxDecoration(
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.4),
                      width: 2.w,
                    ),
                  )
                : null,
            padding: (controller.focusedField.value == 'birthDate' && controller.isEditing.value)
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
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(
                    color: (controller.focusedField.value == 'birthDate' && controller.isEditing.value)
                        ? AppColors.primary
                        : Color(0xFFD9D9D9)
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
                      controller.selectedIsLunar.value ? 'Âm lịch' : 'Dương lịch',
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
                      color: Color(0xFF8C8C8C),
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
          )),
        ),
      ],
    );
  }

  /// Helper to format selected birth date reactively
  String get _displayBirthDate {
    final date = controller.selectedDate.value;
    if (controller.selectedIsLunar.value) {
      final lunarDate = lunar.LunarService.getSolarToLunar(date);
      return '${lunarDate.day.toString().padLeft(2, '0')}/${lunarDate.month.toString().padLeft(2, '0')}/${lunarDate.year}';
    }
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  /// Build birth time section
  Widget _buildBirthTimeSection() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Giờ sinh',
                style: _labelTextStyle,
              ),
              SizedBox(height: 8.h),
              Container(
                margin: EdgeInsets.only(top: 2.h),
                child: Obx(() => Container(
                  decoration: (controller.focusedField.value == 'birthHour' && controller.isEditing.value)
                      ? BoxDecoration(
                          borderRadius: BorderRadius.circular(16.r),
                          border: Border.all(
                            color: AppColors.primary.withValues(alpha: 0.4),
                            width: 2.w,
                          ),
                        )
                      : null,
                  padding: (controller.focusedField.value == 'birthHour' && controller.isEditing.value)
                      ? EdgeInsets.all(2.w)
                      : null,
                  child: BirthHourDropdown(
                    selectedHour: controller.selectedBirthHour.value,
                    enabled: controller.isEditing.value,
                    showHeader: false,
                    isFocused: controller.focusedField.value == 'birthHour' && controller.isEditing.value,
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
                )),
              ),
            ],
          ),
        ),
        SizedBox(width: 16.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Năm xem',
                style: _labelTextStyle,
              ),
              SizedBox(height: 8.h),
              Container(
                margin: EdgeInsets.only(top: 2.h),
                child: Obx(() => Container(
                  decoration: (controller.focusedField.value == 'viewYear' && controller.isEditing.value)
                      ? BoxDecoration(
                          borderRadius: BorderRadius.circular(16.r),
                          border: Border.all(
                            color: AppColors.primary.withValues(alpha: 0.4),
                            width: 2.w,
                          ),
                        )
                      : null,
                  padding: (controller.focusedField.value == 'viewYear' && controller.isEditing.value)
                      ? EdgeInsets.all(2.w)
                      : null,
                  child: YearDropdown(
                    selectedYear: controller.selectedViewYear.value,
                    enabled: controller.isEditing.value,
                    showHeader: false,
                    isFocused: controller.focusedField.value == 'viewYear' && controller.isEditing.value,
                    onTap: () {
                      if (controller.isEditing.value) {
                        controller.setFocusedField('viewYear');
                      }
                    },
                    onChanged: (String? year) {
                      if (controller.isEditing.value && year != null) {
                        controller.updateViewYear(year);
                      }
                    },
                  ),
                )),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Build gender section
  Widget _buildGenderSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Giới tính',
          style: _labelTextStyle,
        ),
        SizedBox(height: 8.h),
        Obx(() => Row(
          children: controller.genderOptions.map((gender) {
            final isSelected = controller.selectedGender.value == gender;
            return GestureDetector(
              onTap: controller.isEditing.value ? () => controller.updateGender(gender) : null,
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
                          color:  AppColors.primary,
                          width: 1.w,
                        ),
                      ),
                      child: isSelected
                          ? Center(
                              child: Container(
                                width: 8.w,
                                height: 8.w,
                                decoration: BoxDecoration(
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
        )),
      ],
    );
  }

  /// Build birth place field
  Widget _buildBirthPlaceField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Nơi sinh',
          style: _labelTextStyle,
        ),
        SizedBox(height: 8.h),
        Container(
          margin: EdgeInsets.only(top: 2.h),
          child: Obx(() => Container(
            decoration: (controller.focusedField.value == 'birthPlace' && controller.isEditing.value)
                ? BoxDecoration(
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.4),
                      width: 2.w,
                    ),
                  )
                : null,
            padding: (controller.focusedField.value == 'birthPlace' && controller.isEditing.value)
                ? EdgeInsets.all(2.w)
                : null,
            child: TextField(
              controller: controller.birthPlaceController,
              enabled: controller.isEditing.value,
              style: _textFieldTextStyle,
              decoration: _buildTextFieldDecoration('Nhập nơi sinh', 'birthPlace'),
              onTap: () {
                if (controller.isEditing.value) {
                  controller.setFocusedField('birthPlace');
                }
              },
              onChanged: (value) {
                controller.setFocusedField('birthPlace');
              },
            ),
          )),
        ),
      ],
    );
  }

  /// Build save button
  Widget _buildSaveButton() {
    return Obx(() => controller.isEditing.value
        ? Container(
            width: double.infinity,
            padding: EdgeInsets.all(24.w),
            child: ElevatedButton(
              onPressed: controller.saveProfile,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(vertical: 12.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16.r),
                ),
                elevation: 0,
              ),
              child: Text(
                'Lưu thông tin',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          )
        : SizedBox.shrink());
  }
}

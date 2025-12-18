import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../controllers/profile_details_controller.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/custom_back_button.dart';
import '../../../core/widgets/profile_details_fields.dart';

class ProfileDetailsView extends GetView<ProfileDetailsController> {
  const ProfileDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAppBar(),
      body: GestureDetector(
        onTap: () => controller.setFocusedField(''),
        child: Column(
          children: [
            Expanded(
              child: ProfileDetailsFields(controller: controller),
            ),
            _buildSaveButton(),
          ],
        ),
      ),
    );
  }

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
                      color: const Color(0xFFD0D5DD),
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
            : const SizedBox.shrink()),
      ],
    );
  }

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
        : const SizedBox.shrink());
  }
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../controllers/horoscope_controller.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/pattern_background.dart';
import '../../../routes/app_pages.dart';
import '../../../core/widgets/active_sheet_card.dart';
import '../../../core/widgets/premium_card_widget.dart';
import '../../../core/services/horoscope_storage_service.dart';
import '../widgets/saved_sheets_list.dart';
import '../../../core/widgets/premium_usage_dialog.dart';
import '../../../core/controllers/premium_controller.dart';
import '../../../core/services/horoscope_premium_service.dart';

class HoroscopeView extends GetView<HoroscopeController> {
  const HoroscopeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.primary,
      child: RefreshIndicator(
        onRefresh: controller.refreshData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Stack(
            children: [
              // Background layers
              PatternBackground.utilities(),
              PatternBackground.utilitiesCircle(),
              // Foreground content
              SafeArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 16.h),
                    _buildHeader(),
                    SizedBox(height: 20.h),
                    _buildActiveSheetCard(),
                    SizedBox(height: 36.h),
                    _buildPremiumCard(),
                    SizedBox(height: 20.h),
                    _buildSheetListSection(),
                    SizedBox(height: 24.h),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Khám phá lá số của bạn',
            style: TextStyle(
              fontSize: 16.sp,
              color: Colors.white,
              fontWeight: FontWeight.w400,
            ),
          ),
          SizedBox(height: 4.h),
          Obx(() {
            // Safety check for controller availability
            if (!Get.isRegistered<HoroscopeController>()) {
              return Text(
                'Xin chào!',
                style: TextStyle(
                  fontSize: 18.sp,
                  color: AppColors.white,
                  fontWeight: FontWeight.w700,
                ),
              );
            }

            return Text(
              'Xin chào, ${controller.userName.value}!',
              style: TextStyle(
                fontSize: 18.sp,
                color: AppColors.white,
                fontWeight: FontWeight.w700,
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildActiveSheetCard() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Obx(() {
        // Safety check for controller availability
        if (!Get.isRegistered<HoroscopeController>()) {
          return const SizedBox.shrink();
        }

        // If no horoscopes exist, show create prompt
        if (!controller.hasHoroscopes) {
          return _buildCreateHoroscopePrompt();
        }

        final sheet = controller.activeSheet.value;
        if (sheet == null) {
          return _buildCreateHoroscopePrompt();
        }

        return ActiveSheetCard(
          sheet: sheet,
          genderLabel: controller.genderLabel(sheet.gender),
          onTap: () => _navigateToDetail(sheet),
          onUpgradeTap: _navigateToUpgrade,
        );
      }),
    );
  }

  /// Build a prompt card to create first horoscope
  Widget _buildCreateHoroscopePrompt() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(24.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12.r,
            offset: Offset(0, 6.h),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(
            Icons.stars_rounded,
            size: 48.sp,
            color: AppColors.primary,
          ),
          SizedBox(height: 16.h),
          Text(
            'Tạo lá số đầu tiên',
            style: TextStyle(
              fontSize: 18.sp,
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            'Bắt đầu hành trình khám phá bản thân\nqua lá số tử vi của bạn',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14.sp,
              color: AppColors.textSecondary,
              height: 1.4,
            ),
          ),
          SizedBox(height: 20.h),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Get.toNamed(Routes.HOROSCOPE_CREATE),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.white,
                padding: EdgeInsets.symmetric(vertical: 14.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16.r),
                ),
                elevation: 3,
              ),
              child: Text(
                'Tạo lá số ngay',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Extract navigation logic outside Obx to avoid reactive conflicts
  void _navigateToUpgrade() {
    try {
      // Navigate to premium upgrade screen
      Get.toNamed(
        Routes.PREMIUM_UPGRADE,
        arguments: {'source': 'horoscope_card'},
      );
    } catch (e) {
      print('❌ Navigation to premium upgrade failed: $e');
    }
  }

  /// Navigate to horoscope detail view with horoscope data
  void _navigateToDetail(HoroscopeSheet sheet) async {
    try {
      // Kiểm tra xem lá số này đã được unlock premium chưa
      final premiumService = HoroscopePremiumService.instance;
      final isPremiumUnlocked = premiumService.isSheetPremiumUnlocked(sheet.name);

      // Nếu lá số đã được unlock premium, navigate trực tiếp với premium access
      if (isPremiumUnlocked) {
        await _navigateToDetailWithPremium(sheet);
        return;
      }

      // Nếu lá số chưa được unlock, kiểm tra trạng thái premium của user
      final premiumController = PremiumController.instance;
      final premiumStatus = premiumController.premiumStatus;

      switch (premiumStatus) {
        case PremiumStatus.unlimited:
          // User có premium vô hạn -> navigate với premium access
          await _navigateToDetailWithPremium(sheet);
          break;

        case PremiumStatus.limited:
          // User có premium hữu hạn -> hiển thị dialog xác nhận
          final remainingSheets = premiumController.horoscopeSheetsCount;

          await PremiumUsageDialog.show(
            sheetName: sheet.name,
            remainingSheets: remainingSheets,
            onConfirm: () async {
              // Người dùng đồng ý sử dụng premium
              final success = await premiumController.useHoroscopeSheet();
              if (success) {
                // Đánh dấu lá số này là đã unlock premium
                await premiumService.markSheetAsPremium(sheet.name);
                // Navigate đến chi tiết với premium access
                await _navigateToDetailWithPremium(sheet);
              } else {
                print('❌ Failed to use premium sheet');
              }
            },
            onCancel: () {
              // Người dùng không đồng ý, navigate với content free
              _navigateToDetailWithoutPremium(sheet);
            },
          );
          break;

        case PremiumStatus.free:
          // User free -> navigate với free access
          _navigateToDetailWithoutPremium(sheet);
          break;
      }

    } catch (e) {
      print('❌ Navigation to detail failed: $e');
    }
  }

  /// Navigate to detail với premium access (full content)
  Future<void> _navigateToDetailWithPremium(HoroscopeSheet sheet) async {
    try {
      // Load all horoscope items and find the one with matching name
      final storageService = HoroscopeStorageService.instance;
      final horoscopeList = await storageService.loadHoroscopeList();
      final savedItem = horoscopeList.firstWhere(
        (item) => item.name == sheet.name,
        orElse: () => throw Exception('Horoscope not found'),
      );

      // Convert HoroscopeSheet data to detail arguments with premium access
      final arguments = <String, dynamic>{
        'name': sheet.name,
        'gender': controller.genderLabel(sheet.gender),
        'birthPlace': savedItem.birthPlace,
        'cungMenh': sheet.destiny,
        'cungThan': sheet.body,
        'birthDate': _parseBirthDate(sheet.birthDate),
        'birthHour': sheet.timeRange,
        'viewYear': savedItem.viewYear,
        'imageUrl': savedItem.imageUrl,
        'localImagePath': savedItem.localImagePath,
        'isPremiumAccess': true, // Đánh dấu có premium access
        'horoscopeData': savedItem.horoscopeData ?? {
          'name': sheet.name,
          'gender': controller.genderLabel(sheet.gender),
          'birthDate': sheet.birthDate,
          'birthHour': sheet.timeRange,
          'cungMenh': sheet.destiny,
          'cungThan': sheet.body,
        },
      };

      // Navigate to detail view
      Get.toNamed('/horoscope-detail', arguments: arguments);
      print('✅ Navigated to premium detail for: ${sheet.name}');
    } catch (e) {
      print('❌ Navigation to premium detail failed: $e');
    }
  }

  /// Navigate to detail với free access (limited content)
  void _navigateToDetailWithoutPremium(HoroscopeSheet sheet) async {
    try {
      // Load all horoscope items and find the one with matching name
      final storageService = HoroscopeStorageService.instance;
      final horoscopeList = await storageService.loadHoroscopeList();
      final savedItem = horoscopeList.firstWhere(
        (item) => item.name == sheet.name,
        orElse: () => throw Exception('Horoscope not found'),
      );

      // Convert HoroscopeSheet data to detail arguments with free access
      final arguments = <String, dynamic>{
        'name': sheet.name,
        'gender': controller.genderLabel(sheet.gender),
        'birthPlace': savedItem.birthPlace,
        'cungMenh': sheet.destiny,
        'cungThan': sheet.body,
        'birthDate': _parseBirthDate(sheet.birthDate),
        'birthHour': sheet.timeRange,
        'viewYear': savedItem.viewYear,
        'imageUrl': savedItem.imageUrl,
        'localImagePath': savedItem.localImagePath,
        'isPremiumAccess': false, // Đánh dấu không có premium access
        'horoscopeData': savedItem.horoscopeData ?? {
          'name': sheet.name,
          'gender': controller.genderLabel(sheet.gender),
          'birthDate': sheet.birthDate,
          'birthHour': sheet.timeRange,
          'cungMenh': sheet.destiny,
          'cungThan': sheet.body,
        },
      };

      // Navigate to detail view
      Get.toNamed('/horoscope-detail', arguments: arguments);
      print('✅ Navigated to free detail for: ${sheet.name}');
    } catch (e) {
      print('❌ Navigation to free detail failed: $e');
    }
  }

  /// Parse birth date string back to DateTime
  DateTime _parseBirthDate(String birthDateString) {
    try {
      // Parse format "dd/MM/yyyy"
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
    return DateTime.now();
  }

  Widget _buildSheetListSection() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 10.r,
              offset: Offset(0, 4.h),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Lá số của bạn',
                  style: TextStyle(
                    fontSize: 18.sp,
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                TextButton.icon(
                  onPressed: () => Get.toNamed(Routes.HOROSCOPE_CREATE),
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 6.h,
                    ),
                    backgroundColor: const Color(0xFFEEF4FF),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                  ),
                  icon: Icon(
                    Icons.add,
                    size: 15.sp,
                    color: const Color(0xFF2D31A6),
                  ),
                  label: Text(
                    'Thêm',
                    style: TextStyle(
                      fontSize: 16.sp,
                      color: const Color(0xFF2D31A6),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            Obx(() {
              // Safety check for controller availability
              if (!Get.isRegistered<HoroscopeController>()) {
                return const SizedBox.shrink();
              }

              // Use a concrete list to register Rx dependency inside Obx
              final sheets = controller.savedSheets.toList();
              return SavedSheetsList(
                sheets: sheets,
                genderColor: controller.genderColor,
                genderLabel: controller.genderLabel,
                onSheetTap: _navigateToDetail,
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildPremiumCard() {
    return PremiumCardWidget();
  }
}

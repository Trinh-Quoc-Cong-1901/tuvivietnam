import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../controllers/main_controller.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/device_utils.dart';
import '../../horoscope/views/horoscope_view.dart';
import '../../compatibility/views/compatibility_view.dart';
import '../../utilities/views/utilities_view.dart';
import '../../profile/views/profile_view.dart';

class MainView extends GetView<MainController> {
  const MainView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Obx(() {
        // Safety check for controller availability
        if (!Get.isRegistered<MainController>()) {
          return const Center(child: CircularProgressIndicator());
        }

        return IndexedStack(
          index: controller.tabIndex.value,
          children: const [
            HoroscopeView(),      // 0: Luận giải
            CompatibilityView(),  // 1: Tương hợp
            UtilitiesView(),      // 2: Tiện ích
            ProfileView(),        // 3: Cá nhân
          ],
        );
      }),
      bottomNavigationBar: Obx(() {
        // Ensure controller is properly initialized before building bottom nav
        if (!Get.isRegistered<MainController>()) {
          return const SizedBox.shrink();
        }
        return _buildBottomNavBar();
      }),
    );
  }

  Widget _buildBottomNavBar() {
    // Get current tab index once to avoid multiple reactive calls
    final currentIndex = controller.tabIndex.value;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Container(
          height: 75.h,
          child: Stack(
            children: [
              // Nav items row
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => controller.changeTabIndex(0),
                      behavior: HitTestBehavior.opaque,
                      child: _buildNavItem(
                        index: 0,
                        iconPath: 'assets/icons/luangiai.png',
                        activeIconPath: 'assets/icons/luangiaichon.png',
                        label: 'Luận giải',
                        isActive: currentIndex == 0,
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => controller.changeTabIndex(1),
                      behavior: HitTestBehavior.opaque,
                      child: _buildNavItem(
                        index: 1,
                        iconPath: 'assets/icons/tuonghop.png',
                        activeIconPath: 'assets/icons/tuonghopchon.png',
                        label: 'Tương hợp',
                        isActive: currentIndex == 1,
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => controller.changeTabIndex(2),
                      behavior: HitTestBehavior.opaque,
                      child: _buildNavItem(
                        index: 2,
                        iconPath: 'assets/icons/tienich.png',
                        activeIconPath: 'assets/icons/tienichchon.png',
                        label: 'Tiện ích',
                        isActive: currentIndex == 2,
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => controller.changeTabIndex(3),
                      behavior: HitTestBehavior.opaque,
                      child: _buildNavItem(
                        index: 3,
                        iconPath: 'assets/icons/canhan.png',
                        activeIconPath: 'assets/icons/canhanchon.png',
                        label: 'Cá nhân',
                        isActive: currentIndex == 3,
                      ),
                    ),
                  ),
                ],
              ),
              // Bottom indicator with smooth animation
              AnimatedPositioned(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                bottom: 0,
                left: _getIndicatorLeft(currentIndex),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                  height: 3.h,
                  width: _getIndicatorWidth(),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(1.5.r),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  double _getIndicatorLeft(int tabIndex) {
    // Calculate position relative to container (including padding area)
    final screenWidth = Get.width;
    final tabWidth = screenWidth / 4; // Full screen width divided by 4 tabs

    return (tabIndex * tabWidth); // Offset by container padding
  }

  double _getIndicatorWidth() {
    // Calculate full tab width including padding
    final screenWidth = Get.width;
    final tabWidth = screenWidth / 4; // Full screen width divided by 4 tabs

    return tabWidth; // Full tab width from edge to edge
  }

  Widget _buildNavItem({
    required int index,
    required String iconPath,
    required String activeIconPath,
    required String label,
    required bool isActive,
  }) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: DeviceUtils.isIPad ? 5.h : 8.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: Image.asset(
                isActive ? activeIconPath : iconPath,
                key: ValueKey(isActive ? 'active_$index' : 'inactive_$index'),
                width: DeviceUtils.isIPad ? 20.w : 24.w,
                height: DeviceUtils.isIPad ? 20.w : 24.w,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return Icon(
                    Icons.error_outline,
                    size: DeviceUtils.isIPad ? 20.sp : 24.sp,
                    color: isActive ? AppColors.primary : Colors.grey,
                  );
                },
              ),
            ),
            SizedBox(height: DeviceUtils.isIPad ? 2.h : 4.h),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              style: TextStyle(
                fontSize: DeviceUtils.isIPad ? 10.sp : 14.sp,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
                color: isActive ? AppColors.primary : Colors.grey,
              ),
              child: Text(label),
            ),
          ],
        ),
      );
  }
}
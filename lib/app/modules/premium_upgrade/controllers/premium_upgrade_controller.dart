import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../core/models/premium_models.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/controllers/premium_controller.dart';
import '../widgets/purchase_success_dialog.dart';

class PremiumUpgradeController extends GetxController {
  // Observable variables
  final RxBool isLoading = false.obs;
  final Rx<PremiumPlanType?> selectedPlanType = Rx<PremiumPlanType?>(null);
  final Rx<PremiumPlanType?> expandedPlanType = Rx<PremiumPlanType?>(null);
  final RxString source = ''.obs;

  // Premium plans data
  final RxList<PremiumPlan> premiumPlans = PremiumPlan.getDefaultPlans().obs;

  @override
  void onInit() {
    super.onInit();
    print('🚀 PremiumUpgradeController: Initializing...');

    try {
      // Get source from arguments
      final args = Get.arguments as Map<String, dynamic>?;
      source.value = args?['source'] as String? ?? '';
      print('🚀 PremiumUpgradeController: Source = ${source.value}');

      // Set default selected plan to individual plan
      selectedPlanType.value = PremiumPlanType.individual;
      print('🚀 PremiumUpgradeController: Default plan selected = ${selectedPlanType.value}');

      // Set default expanded plan to individual plan (auto open)
      expandedPlanType.value = PremiumPlanType.individual;
      print('🚀 PremiumUpgradeController: Default plan expanded = ${expandedPlanType.value}');

      print('✅ PremiumUpgradeController: Initialization completed successfully');
    } catch (e) {
      print('❌ PremiumUpgradeController: Initialization failed: $e');
      print('❌ Stack trace: ${StackTrace.current}');
    }
  }

  // Helper property to get selected plan as string for backward compatibility
  String get selectedPlan {
    switch (selectedPlanType.value) {
      case PremiumPlanType.individual:
        return 'plan_1';
      case PremiumPlanType.family:
        return 'plan_2';
      case PremiumPlanType.extended:
        return 'plan_3';
      case PremiumPlanType.lifetime:
        return 'plan_4';
      case null:
        return '';
    }
  }

  void selectPlan(String planId) {
    switch (planId) {
      case 'plan_1':
        selectedPlanType.value = PremiumPlanType.individual;
        break;
      case 'plan_2':
        selectedPlanType.value = PremiumPlanType.family;
        break;
      case 'plan_3':
        selectedPlanType.value = PremiumPlanType.extended;
        break;
      case 'plan_4':
        selectedPlanType.value = PremiumPlanType.lifetime;
        break;
      default:
        selectedPlanType.value = null;
    }
  }

  void togglePlan(String planId) {
    // Convert planId to PremiumPlanType
    PremiumPlanType? planType;
    switch (planId) {
      case 'plan_1':
        planType = PremiumPlanType.individual;
        break;
      case 'plan_2':
        planType = PremiumPlanType.family;
        break;
      case 'plan_3':
        planType = PremiumPlanType.extended;
        break;
      case 'plan_4':
        planType = PremiumPlanType.lifetime;
        break;
    }

    if (planType != null) {
      // Select the plan for purchase
      selectedPlanType.value = planType;

      // Toggle expand/collapse
      if (expandedPlanType.value == planType) {
        expandedPlanType.value = null; // Collapse if already expanded
      } else {
        expandedPlanType.value = planType; // Expand
      }
    }
  }

  PremiumPlan? get currentSelectedPlan {
    if (selectedPlanType.value == null) return null;
    return premiumPlans.firstWhereOrNull(
      (plan) => plan.type == selectedPlanType.value,
    );
  }

  void handleUpgrade() async {
    isLoading.value = true;

    // Simulate purchase process
    await Future.delayed(const Duration(seconds: 2));

    try {
      // Process purchase and save data
      await _processPurchase();
      isLoading.value = false;

      // Show success popup
      _showPurchaseSuccessDialog();
    } catch (e) {
      isLoading.value = false;
      print('❌ Purchase failed: $e');
      // Show error dialog if needed
    }
  }

  Future<void> _processPurchase() async {
    final selectedPlan = currentSelectedPlan;
    if (selectedPlan == null) return;

    try {
      // Get reactive premium controller
      final premiumController = PremiumController.instance;

      // Check if it's lifetime plan
      if (selectedPlan.slotCount == -1) {
        // Lifetime plan - set premium lifetime status
        await premiumController.setPremiumLifetime(true);
        print('✅ Lifetime premium activated');
      } else {
        // Regular plan - add horoscope sheets
        await premiumController.addHoroscopeSheets(selectedPlan.slotCount);
        print('✅ Added ${selectedPlan.slotCount} horoscope sheets');
      }

      print('✅ Purchase processed: ${selectedPlan.title}');
      print('✅ Premium status will update immediately across all screens');
    } catch (e) {
      print('❌ Error processing purchase: $e');
      // Fallback to direct storage service if reactive controller fails
      if (selectedPlan.slotCount == -1) {
        await StorageService.setPremiumLifetime(true);
      } else {
        await StorageService.addHoroscopeSheets(selectedPlan.slotCount);
      }
      print('⚠️ Used fallback storage service');
    }
  }

  void _showPurchaseSuccessDialog() {
    final selectedPlan = currentSelectedPlan;
    if (selectedPlan == null) return;

    // Get slot count for selected plan
    final slotsAdded = selectedPlan.slotCount == -1 ? 0 : selectedPlan.slotCount;

    // Calculate actual total based on reactive controller data
    String totalSlots;
    try {
      // Get reactive premium controller
      final premiumController = PremiumController.instance;

      if (premiumController.hasPremiumLifetime) {
        totalSlots = "Không giới hạn";
      } else {
        final currentTotal = premiumController.horoscopeSheetsCount;
        totalSlots = "$currentTotal lá số";
      }
      print('✅ Using reactive controller for dialog data');
    } catch (e) {
      print('❌ Error accessing reactive controller in dialog, using storage service fallback');
      // Fallback to storage service
      if (StorageService.hasPremiumLifetime) {
        totalSlots = "Không giới hạn";
      } else {
        final currentTotal = StorageService.horoscopeSheetsCount;
        totalSlots = "$currentTotal lá số";
      }
    }

    Get.dialog(
      PurchaseSuccessDialog(
        slotsAdded: slotsAdded,
        totalSlots: totalSlots,
      ),
      barrierDismissible: false,
      barrierColor: Colors.black54,
    );
  }

  /// Show plan details bottom sheet
  void showPlanDetails(String planId) {
    try {
      // Convert string planId to PremiumPlanType
      PremiumPlanType? planType;
      switch (planId) {
        case 'plan_1':
          planType = PremiumPlanType.individual;
          break;
        case 'plan_2':
          planType = PremiumPlanType.family;
          break;
        case 'plan_3':
          planType = PremiumPlanType.extended;
          break;
        case 'plan_4':
          planType = PremiumPlanType.lifetime;
          break;
      }

      if (planType == null) {
        print('Invalid plan ID: $planId');
        return;
      }

      final plan = premiumPlans.firstWhere(
        (plan) => plan.type == planType,
      );

      Get.bottomSheet(
        _buildPlanDetailsSheet(plan),
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
      );
    } catch (e) {
      print('Plan not found: $planId');
    }
  }

  /// Build plan details bottom sheet
  Widget _buildPlanDetailsSheet(PremiumPlan plan) {
    return Container(
      height: Get.height * 0.7,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24.r),
        ),
      ),
      child: Column(
        children: [
          // Handle bar
          Container(
            margin: EdgeInsets.only(top: 8.h),
            width: 40.w,
            height: 4.h,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2.r),
            ),
          ),

          // Header
          Padding(
            padding: EdgeInsets.all(20.w),
            child: Row(
              children: [
                Image.asset(
                  plan.iconPath,
                  width: 48.w,
                  height: 48.w,
                ),
                SizedBox(width: 16.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        plan.title,
                        style: TextStyle(
                          fontSize: 20.sp,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF2E2E2E),
                        ),
                      ),
                      Text(
                        '${plan.displayPrice} • ${plan.duration}',
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF3538CD),
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Get.back(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
          ),

          Divider(height: 1.h, color: Colors.grey[200]),

          // Content
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(20.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final group in plan.detailGroups) ...[
                    if (group.title.isNotEmpty) ...[
                      Text(
                        group.title,
                        style: TextStyle(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF2E2E2E),
                        ),
                      ),
                      SizedBox(height: 12.h),
                    ],
                    for (final item in group.items) ...[
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            margin: EdgeInsets.only(top: 6.h, right: 12.w),
                            width: 6.w,
                            height: 6.w,
                            decoration: const BoxDecoration(
                              color: Color(0xFF4CAF50),
                              shape: BoxShape.circle,
                            ),
                          ),
                          Expanded(
                            child: Text(
                              item.content,
                              style: TextStyle(
                                fontSize: 15.sp,
                                fontWeight: FontWeight.w400,
                                color: const Color(0xFF2E2E2E),
                                height: 1.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 8.h),
                    ],
                    SizedBox(height: 16.h),
                  ],
                ],
              ),
            ),
          ),

          // Bottom button
          Padding(
            padding: EdgeInsets.all(20.w),
            child: SizedBox(
              width: double.infinity,
              height: 48.h,
              child: ElevatedButton(
                onPressed: () {
                  Get.back();
                  // Convert PremiumPlanType back to string ID for selectPlan method
                  String planId;
                  switch (plan.type) {
                    case PremiumPlanType.individual:
                      planId = 'plan_1';
                      break;
                    case PremiumPlanType.family:
                      planId = 'plan_2';
                      break;
                    case PremiumPlanType.extended:
                      planId = 'plan_3';
                      break;
                    case PremiumPlanType.lifetime:
                      planId = 'plan_4';
                      break;
                  }
                  selectPlan(planId);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF444CE7),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24.r),
                  ),
                ),
                child: Text(
                  'Chọn ${plan.title}',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }


}
import 'package:get/get.dart';

class PremiumUpgradeController extends GetxController {
  // Observable variables
  final RxBool isLoading = false.obs;
  final RxString selectedPlan = ''.obs;
  final RxString source = ''.obs;

  // Premium plans data (simplified)
  final RxList<Map<String, dynamic>> premiumPlans = <Map<String, dynamic>>[
    {
      'id': 'individual',
      'title': 'Gói Cá Nhân',
      'price': '79.000 Đ',
      'subtitle': '1 lá số',
      'features': [
        'Tạo lá số và luận giải chi tiết',
        'Luận giải trọn đời',
        'Tử vi đại vận 10 năm',
        'Tử vi tiểu vận trong năm'
      ],
      'isPopular': true,
    },
    {
      'id': 'family_5',
      'title': 'Gói Gia Đình',
      'price': '299.000 Đ',
      'subtitle': 'Mua 5 tặng 2',
      'originalPrice': '7 lá số',
      'features': [],
      'isPopular': false,
    },
    {
      'id': 'extended_10',
      'title': 'Gói Mở Rộng',
      'price': '399.000 Đ',
      'subtitle': 'Mua 10 tặng 5',
      'originalPrice': '15 lá số',
      'features': [],
      'isPopular': false,
    },
    {
      'id': 'lifetime',
      'title': 'Gói Trọn Đời',
      'price': '999.000 Đ',
      'subtitle': 'Xem trọn đời',
      'originalPrice': 'Không giới hạn',
      'features': [],
      'isPopular': false,
    },
  ].obs;

  @override
  void onInit() {
    super.onInit();

    // Get source from arguments
    final args = Get.arguments as Map<String, dynamic>?;
    source.value = args?['source'] as String? ?? '';

    // Set default selected plan
    selectedPlan.value = 'individual';
  }

  void selectPlan(String planId) {
    selectedPlan.value = planId;
  }

  Map<String, dynamic>? get currentSelectedPlan {
    return premiumPlans.firstWhereOrNull(
      (plan) => plan['id'] == selectedPlan.value,
    );
  }

  void handleUpgrade() {
    if (selectedPlan.value.isEmpty) return;

    isLoading.value = true;

    // Simulate purchase process
    Future.delayed(const Duration(seconds: 2), () {
      isLoading.value = false;

      // Show success message
      Get.snackbar(
        'Thành công',
        'Nâng cấp premium thành công!',
        snackPosition: SnackPosition.TOP,
      );

      // Navigate back or to appropriate screen
      Get.back();
    });
  }

  @override
  void onClose() {
    super.onClose();
  }
}
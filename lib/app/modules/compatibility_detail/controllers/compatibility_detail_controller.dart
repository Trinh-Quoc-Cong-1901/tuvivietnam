import 'package:get/get.dart';

class CompatibilityDetailController extends GetxController {
  var currentIndex = 0.obs;
  var isDropdownOpen = false.obs;

  final List<String> sections = [
    'Tổng quan',
    'Tình cảm & duyên phận',
    'Phong cách làm việc',
    'Sự nghiệp & tài chính',
    'Gia đạo & đời sống chung',
    'Duyên con cái',
    'Nghiệp duyên & hậu vận',
    'Lời khuyên',
  ];

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args != null && args['initialIndex'] != null) {
      currentIndex.value = args['initialIndex'];
    }
  }

  void nextSection() {
    if (currentIndex.value < sections.length - 1) {
      currentIndex.value++;
    }
  }

  void previousSection() {
    if (currentIndex.value > 0) {
      currentIndex.value--;
    }
  }

  void selectSection(int index) {
    currentIndex.value = index;
    isDropdownOpen.value = false;
  }

  void toggleDropdown() {
    isDropdownOpen.value = !isDropdownOpen.value;
  }

  @override
  void onReady() {
    super.onReady();
  }

  @override
  void onClose() {
    super.onClose();
  }
}

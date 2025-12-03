import 'package:get/get.dart';
import '../../horoscope_palace_detail/controllers/horoscope_palace_detail_controller.dart';
import '../../main/controllers/main_controller.dart';

class HoroscopeInterpretationController extends GetxController {
  // Data from previous screen
  final Rx<Map<String, dynamic>?> horoscopeData = Rx<Map<String, dynamic>?>(null);
  final RxString name = ''.obs;
  final RxString birthDate = ''.obs;
  final RxString birthHour = ''.obs;
  final RxString gender = ''.obs;
  final RxString birthPlace = ''.obs;
  final RxString viewYear = ''.obs;

  @override
  void onInit() {
    super.onInit();
    _initializeFromArguments();
  }

  void _initializeFromArguments() {
    final arguments = Get.arguments as Map<String, dynamic>?;
    if (arguments != null) {
      horoscopeData.value = arguments['horoscopeData'] as Map<String, dynamic>?;
      name.value = arguments['name'] as String? ?? '';
      birthDate.value = _formatBirthDate(arguments['birthDate']);
      birthHour.value = arguments['birthHour'] as String? ?? '';
      gender.value = arguments['gender'] as String? ?? '';
      birthPlace.value = arguments['birthPlace'] as String? ?? '';
      viewYear.value = arguments['viewYear'] as String? ?? '';
    }
  }

  String _formatBirthDate(dynamic birthDate) {
    if (birthDate is DateTime) {
      return '${birthDate.day.toString().padLeft(2, '0')}/${birthDate.month.toString().padLeft(2, '0')}/${birthDate.year}';
    } else if (birthDate is String) {
      return birthDate;
    }
    return '';
  }

  void navigateToPalaceDetail({int? pageNumber, String? palaceName}) {
    // Delete existing controller to ensure fresh state
    Get.delete<HoroscopePalaceDetailController>(force: true);

    Get.toNamed('/horoscope-palace-detail', arguments: {
      'source': 'interpretation',
      'pageNumber': pageNumber ?? 1, // Default to overview page
      'palaceName': palaceName ?? 'Tổng quan',
      'horoscopeData': horoscopeData.value,
      'name': name.value,
      'birthDate': birthDate.value,
      'birthHour': birthHour.value,
      'gender': gender.value,
      'birthPlace': birthPlace.value,
      'viewYear': viewYear.value,
    });
  }

  void handleBackNavigation() {
    // Navigate back to horoscope view (MainView with tab index 0)
    Get.until((route) => route.settings.name == '/main');

    // Ensure the horoscope tab is selected (tab index 0)
    try {
      final mainController = Get.find<MainController>();
      mainController.changeTabIndex(0);
    } catch (e) {
      // MainController not found, this is fine as the tab might already be correct
    }
  }
}
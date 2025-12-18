import 'package:get/get.dart';
import '../../horoscope_palace_detail/controllers/horoscope_palace_detail_controller.dart';
import '../../horoscope/controllers/horoscope_controller.dart';

class HoroscopeInterpretationController extends GetxController {
  // Data from previous screen
  final Rx<Map<String, dynamic>?> horoscopeData = Rx<Map<String, dynamic>?>(null);
  final RxString name = ''.obs;
  final RxString birthDate = ''.obs;
  final RxString birthHour = ''.obs;
  final RxString gender = ''.obs;
  final RxString birthPlace = ''.obs;
  final RxString viewYear = ''.obs;
  final RxString source = ''.obs; // Track navigation source

  // Horoscope image data
  final RxString imageUrl = ''.obs;
  final RxString localImagePath = ''.obs;

  @override
  void onInit() {
    super.onInit();
    _initializeFromArguments();
  }

  void _initializeFromArguments() {
    final arguments = Get.arguments as Map<String, dynamic>?;
    if (arguments != null) {
      source.value = arguments['source'] as String? ?? ''; // Read source
      horoscopeData.value = arguments['horoscopeData'] as Map<String, dynamic>?;
      name.value = arguments['name'] as String? ?? '';
      birthDate.value = _formatBirthDate(arguments['birthDate']);
      birthHour.value = arguments['birthHour'] as String? ?? '';
      gender.value = arguments['gender'] as String? ?? '';
      birthPlace.value = arguments['birthPlace'] as String? ?? '';
      viewYear.value = arguments['viewYear'] as String? ?? '';

      // Initialize image data
      imageUrl.value = arguments['imageUrl'] as String? ?? '';
      localImagePath.value = arguments['localImagePath'] as String? ?? '';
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
      'imageUrl': imageUrl.value,
      'localImagePath': localImagePath.value,
    });
  }

  void handleBackNavigation() async {
    // If coming from horoscope or horoscope_detail, use simple back navigation
    if (source.value == 'horoscope' || source.value == 'horoscope_detail') {
      Get.back();
      return;
    }

    // If coming from horoscope_create (first time user), navigate to horoscope tab
    if (source.value == 'horoscope_create') {
      try {
        // Set the active horoscope based on current data
        if (horoscopeData.value != null || name.value.isNotEmpty) {
          if (Get.isRegistered<HoroscopeController>()) {
            final horoscopeController = Get.find<HoroscopeController>();

            if (horoscopeData.value != null) {
              // Use horoscope data if available
              await horoscopeController.setActiveHoroscopeByData(horoscopeData.value!);
            } else if (name.value.isNotEmpty) {
              // Otherwise use name to find and set active horoscope
              horoscopeController.setActiveHoroscopeByName(name.value);
            }
          }
        }
      } catch (e) {
        print('⚠️ Error setting active horoscope before navigation: $e');
      }

      // Navigate to main screen with horoscope tab selected
      print('🚀 Navigating to horoscope tab after creating first horoscope');
      Get.offAllNamed('/main', arguments: {'initialTab': 0});
      return;
    }

    // For other sources, use simple back navigation as fallback
    Get.back();
  }
}
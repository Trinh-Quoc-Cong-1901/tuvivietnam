import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/models/birth_hour.dart';
import '../../../core/services/compatibility_couple_storage_service.dart';
import '../../../core/services/compatibility_partner_storage_service.dart';
import '../../../core/models/horoscope_api_models.dart';
import '../../main/controllers/main_controller.dart';

enum CoupleGender { male, female }
enum CompatibilityRelation { couple, partner }

class CouplePerson {
  final String name;
  final String destiny;
  final String cungThan;
  final String birthDate;
  final String calendarType;
  final String timeRange;
  final CoupleGender gender;
  final String? imageUrl;
  final HoroscopeData? horoscopeData;

  const CouplePerson({
    required this.name,
    required this.destiny,
    required this.cungThan,
    required this.birthDate,
    required this.calendarType,
    required this.timeRange,
    required this.gender,
    this.imageUrl,
    this.horoscopeData,
  });
}

class CoupleData {
  final CouplePerson personOne;
  final CouplePerson personTwo;
  final String id;

  const CoupleData({
    required this.personOne,
    required this.personTwo,
    required this.id,
  });
}

class CompatibilityCoupleController extends GetxController {
  final CompatibilityCoupleStorageService _coupleStorageService =
      CompatibilityCoupleStorageService.instance;
  final CompatibilityPartnerStorageService _partnerStorageService =
      CompatibilityPartnerStorageService.instance;

  final Rx<CompatibilityRelation> relation = CompatibilityRelation.couple.obs;

  // Danh sách các cặp đôi
  final RxList<CoupleData> couplesList = <CoupleData>[].obs;

  // Compatibility với code cũ - hiển thị cặp đầu tiên hoặc default data
  Rx<CouplePerson> get personOne => (couplesList.isNotEmpty
          ? couplesList.first.personOne
          : const CouplePerson(
              name: 'Nguyễn Thùy Trang',
              destiny: 'Thiên Lương',
              cungThan: 'Mệnh',
              birthDate: '03/06/2002',
              calendarType: 'DL',
              timeRange: 'Tý (23h-1h)',
              gender: CoupleGender.female,
              imageUrl: null,
              horoscopeData: null,
            ))
      .obs;

  Rx<CouplePerson> get personTwo => (couplesList.isNotEmpty
          ? couplesList.first.personTwo
          : const CouplePerson(
              name: 'Lê Anh Tuấn',
              destiny: 'Thiên Cơ',
              cungThan: 'Thiên Di',
              birthDate: '07/09/2000',
              calendarType: 'DL',
              timeRange: 'Mão (7h-9h)',
              gender: CoupleGender.male,
              imageUrl: null,
              horoscopeData: null,
            ))
      .obs;

  @override
  void onInit() {
    super.onInit();
    syncRelationFromArgs();
  }

  void syncRelationFromArgs() {
    final args = Get.arguments as Map<String, dynamic>?;
    final nextRelation = args?['type'] == 'partner'
        ? CompatibilityRelation.partner
        : CompatibilityRelation.couple;
    if (relation.value != nextRelation || couplesList.isEmpty) {
      relation.value = nextRelation;
      _loadFromStorage();
    }
  }

  void smartBackNavigation(BuildContext context) {
    final navigator = Navigator.maybeOf(context);
    if (navigator != null) {
      try {
        var foundTarget = false;
        navigator.popUntil((route) {
          if (route.settings.name == '/main') {
            foundTarget = true;
            return true;
          }
          return false;
        });
        if (foundTarget) {
          // Set tab to compatibility (index 1)
          _setCompatibilityTab();
          return;
        }
      } catch (e) {
        print('❌ Navigator error: $e');
      }
    }

    // Fallback navigation using Get
    try {
      final rootNavigator = Get.key.currentState;
      if (rootNavigator != null) {
        var foundTarget = false;
        rootNavigator.popUntil((route) {
          if (route.settings.name == '/main') {
            foundTarget = true;
            return true;
          }
          return false;
        });
        if (foundTarget) {
          // Set tab to compatibility (index 1)
          _setCompatibilityTab();
          return;
        }
      }
    } catch (e) {
      print('❌ Root navigator error: $e');
    }

    // Final fallback - navigate to main with compatibility tab
    Get.offAllNamed('/main', arguments: {'initialTab': 1});
  }

  void _setCompatibilityTab() {
    try {
      // Try to get MainController and set tab to compatibility (index 1)
      if (Get.isRegistered<MainController>()) {
        final mainController = Get.find<MainController>();
        mainController.changeTabIndex(1);
        print('✅ Set tab to compatibility (index 1)');
      } else {
        print('⚠️ MainController not registered');
      }
    } catch (e) {
      print('⚠️ Error setting compatibility tab: $e');
    }
  }

  Future<void> _loadFromStorage() async {
    try {
      couplesList.clear();

      if (relation.value == CompatibilityRelation.partner) {
        final savedList = await _partnerStorageService.loadPartnersList();
        if (savedList.isNotEmpty) {
          couplesList.value = savedList
              .map((saved) => CoupleData(
                    personOne: _toCouplePersonFromPartner(saved.personOne),
                    personTwo: _toCouplePersonFromPartner(saved.personTwo),
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                  ))
              .toList();
          return;
        }

        final saved = await _partnerStorageService.loadPartnerData();
        if (saved != null) {
          final coupleData = CoupleData(
            personOne: _toCouplePersonFromPartner(saved.personOne),
            personTwo: _toCouplePersonFromPartner(saved.personTwo),
            id: DateTime.now().millisecondsSinceEpoch.toString(),
          );
          couplesList.add(coupleData);
          await _saveListToStorage();
        }
        return;
      }

      final savedList = await _coupleStorageService.loadCouplesList();
      if (savedList.isNotEmpty) {
        couplesList.value = savedList
            .map((saved) => CoupleData(
                  personOne: _toCouplePerson(saved.personOne),
                  personTwo: _toCouplePerson(saved.personTwo),
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                ))
            .toList();
        return;
      }

      // Backward compatibility - load old single couple data
      final saved = await _coupleStorageService.loadCoupleData();
      if (saved != null) {
        final coupleData = CoupleData(
          personOne: _toCouplePerson(saved.personOne),
          personTwo: _toCouplePerson(saved.personTwo),
          id: DateTime.now().millisecondsSinceEpoch.toString(),
        );
        couplesList.add(coupleData);
        // Save to new format
        await _saveListToStorage();
      }
    } catch (e) {
      print('❌ Error loading compatibility data: $e');
    }
  }

  Future<void> applySavedCoupleData(SavedCoupleData data) async {
    relation.value = CompatibilityRelation.couple;
    final newCouple = CoupleData(
      personOne: _toCouplePerson(data.personOne),
      personTwo: _toCouplePerson(data.personTwo),
      id: DateTime.now().millisecondsSinceEpoch.toString(),
    );
    couplesList.add(newCouple);
    await _saveListToStorage();
  }

  Future<void> applySavedPartnerData(SavedPartnerData data) async {
    relation.value = CompatibilityRelation.partner;
    final newCouple = CoupleData(
      personOne: _toCouplePersonFromPartner(data.personOne),
      personTwo: _toCouplePersonFromPartner(data.personTwo),
      id: DateTime.now().millisecondsSinceEpoch.toString(),
    );
    couplesList.add(newCouple);
    await _saveListToStorage();
  }

  Future<void> _saveListToStorage() async {
    try {
      if (relation.value == CompatibilityRelation.partner) {
        final savedDataList = couplesList
            .map((couple) => SavedPartnerData(
                  personOne: _toSavedPartnerPerson(couple.personOne),
                  personTwo: _toSavedPartnerPerson(couple.personTwo),
                ))
            .toList();
        await _partnerStorageService.savePartnersList(savedDataList);
      } else {
        final savedDataList = couplesList
            .map((couple) => SavedCoupleData(
                  personOne: _toSavedCouplePerson(couple.personOne),
                  personTwo: _toSavedCouplePerson(couple.personTwo),
                ))
            .toList();
        await _coupleStorageService.saveCouplesList(savedDataList);
      }
    } catch (e) {
      print('❌ Error saving compatibility list: $e');
    }
  }

  SavedCouplePerson _toSavedCouplePerson(CouplePerson person) {
    return SavedCouplePerson(
      name: person.name,
      destiny: person.destiny,
      cungThan: person.cungThan,
      birthDate: _parseDate(person.birthDate),
      isLunar: person.calendarType == 'AL',
      birthHour: person.timeRange,
      gender: person.gender == CoupleGender.female ? 'Nữ' : 'Nam',
      imageUrl: person.imageUrl,
      horoscopeData: person.horoscopeData,
    );
  }

  SavedPartnerPerson _toSavedPartnerPerson(CouplePerson person) {
    return SavedPartnerPerson(
      name: person.name,
      destiny: person.destiny,
      cungThan: person.cungThan,
      birthDate: _parseDate(person.birthDate),
      isLunar: person.calendarType == 'AL',
      birthHour: person.timeRange,
      gender: person.gender == CoupleGender.female ? 'Nữ' : 'Nam',
      imageUrl: person.imageUrl,
      horoscopeData: person.horoscopeData,
    );
  }

  DateTime _parseDate(String dateStr) {
    try {
      final parts = dateStr.split('/');
      if (parts.length == 3) {
        final day = int.parse(parts[0]);
        final month = int.parse(parts[1]);
        final year = int.parse(parts[2]);
        return DateTime(year, month, day);
      }
    } catch (e) {
      print('❌ Error parsing date: $dateStr');
    }
    return DateTime.now();
  }

  Future<void> removeCoupleAt(int index) async {
    if (index >= 0 && index < couplesList.length) {
      couplesList.removeAt(index);
      await _saveListToStorage();
    }
  }

  CouplePerson _toCouplePerson(SavedCouplePerson data) {
    final hour = BirthHour.findByName(data.birthHour);
    final timeRange = hour != null ? hour.name : data.birthHour;

    // Try to extract destiny and cung thân from horoscope data first
    final destinyInfo = _extractDestinyInfo(data.horoscopeData);
    final extractedDestiny = destinyInfo['destiny'];
    final extractedCungThan = destinyInfo['cungThan'];

    // Use extracted values if available, otherwise fallback to saved values or default
    String finalDestiny = extractedDestiny ??
                         (data.destiny.isNotEmpty && data.destiny != 'Chưa xác định' ? data.destiny : 'Chưa xác định');
    String finalCungThan = extractedCungThan ??
                          (data.cungThan.isNotEmpty && data.cungThan != 'Chưa xác định' ? data.cungThan : 'Chưa xác định');

    print('🔮 [COUPLE] ${data.name}: Extracted destiny=$extractedDestiny, cungThan=$extractedCungThan');

    return CouplePerson(
      name: data.name,
      destiny: finalDestiny,
      cungThan: finalCungThan,
      birthDate: _formatDate(data.birthDate),
      calendarType: data.isLunar ? 'AL' : 'DL',
      timeRange: timeRange,
      gender: data.gender == 'Nữ' ? CoupleGender.female : CoupleGender.male,
      imageUrl: data.imageUrl,
      horoscopeData: data.horoscopeData,
    );
  }

  CouplePerson _toCouplePersonFromPartner(SavedPartnerPerson data) {
    final hour = BirthHour.findByName(data.birthHour);
    final timeRange = hour != null ? hour.name : data.birthHour;

    final destinyInfo = _extractDestinyInfo(data.horoscopeData);
    final extractedDestiny = destinyInfo['destiny'];
    final extractedCungThan = destinyInfo['cungThan'];

    String finalDestiny = extractedDestiny ??
        (data.destiny.isNotEmpty && data.destiny != 'Chưa xác định'
            ? data.destiny
            : 'Chưa xác định');
    String finalCungThan = extractedCungThan ??
        (data.cungThan.isNotEmpty && data.cungThan != 'Chưa xác định'
            ? data.cungThan
            : 'Chưa xác định');

    print(
      '🔮 [PARTNER] ${data.name}: Extracted destiny=$extractedDestiny, cungThan=$extractedCungThan',
    );

    return CouplePerson(
      name: data.name,
      destiny: finalDestiny,
      cungThan: finalCungThan,
      birthDate: _formatDate(data.birthDate),
      calendarType: data.isLunar ? 'AL' : 'DL',
      timeRange: timeRange,
      gender: data.gender == 'Nữ' ? CoupleGender.female : CoupleGender.male,
      imageUrl: data.imageUrl,
      horoscopeData: data.horoscopeData,
    );
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();
    return '$day/$month/$year';
  }

  Color getGenderColor(CoupleGender gender) {
    return gender == CoupleGender.female
        ? AppColors.textFemale
        : AppColors.textMale;
  }

  Color getBackgroundColor(CoupleGender gender) {
    return gender == CoupleGender.female
        ? AppColors.backgroundPink
        : AppColors.backgroundGreen;
  }

  Color getBorderColor(CoupleGender gender) {
    return gender == CoupleGender.female
        ? AppColors.borderFemale
        : AppColors.borderMale;
  }

  String getGenderLabel(CoupleGender gender) {
    return gender == CoupleGender.female ? 'Nữ' : 'Nam';
  }

  String get headerTitle =>
      relation.value == CompatibilityRelation.partner
          ? 'Tương hợp đối tác'
          : 'Tương hợp cặp đôi';

  String get listTitle =>
      relation.value == CompatibilityRelation.partner
          ? 'Lá số đối tác'
          : 'Lá số cặp đôi';

  String get emptyTitle =>
      relation.value == CompatibilityRelation.partner
          ? 'Chưa có lá số đối tác nào'
          : 'Chưa có lá số cặp đôi nào';

  String get emptySubtitle =>
      relation.value == CompatibilityRelation.partner
          ? 'Nhấn "Thêm" để tạo lá số đối tác đầu tiên'
          : 'Nhấn "Thêm" để tạo lá số cặp đôi đầu tiên';

  String get counterpartLabel =>
      relation.value == CompatibilityRelation.partner
          ? 'Lá số đối tác'
          : 'Lá số đối phương';

  /// Extract destiny and cung thân information from horoscope data
  Map<String, String?> _extractDestinyInfo(HoroscopeData? horoscopeData) {
    if (horoscopeData == null) {
      return {'destiny': null, 'cungThan': null};
    }

    String? destiny;
    String? cungThan;

    // Try to extract from horoscopeDetails
    if (horoscopeData.horoscopeDetails != null) {
      final palaces = _findPalacesInApiData(horoscopeData.horoscopeDetails!);

      if (palaces != null) {
        destiny = _extractCungMenhFromPalaces(palaces);
        cungThan = _extractCungThanFromPalaces(palaces);
      }
    }

    return {
      'destiny': destiny,
      'cungThan': cungThan,
    };
  }

  /// Helper method to find palaces data in API response
  Map<String, dynamic>? _findPalacesInApiData(Map<String, dynamic> data) {
    try {
      // Strategy 1: Direct palaces key
      if (data.containsKey('palaces') && data['palaces'] is Map<String, dynamic>) {
        return data['palaces'] as Map<String, dynamic>;
      }

      // Strategy 2: Nested in laso_details
      if (data.containsKey('laso_details') && data['laso_details'] is Map<String, dynamic>) {
        final lasoDetails = data['laso_details'] as Map<String, dynamic>;
        if (lasoDetails.containsKey('palaces') && lasoDetails['palaces'] is Map<String, dynamic>) {
          return lasoDetails['palaces'] as Map<String, dynamic>;
        }
      }

      // Strategy 3: Nested in data.laso_details
      if (data.containsKey('data') && data['data'] is Map<String, dynamic>) {
        final innerData = data['data'] as Map<String, dynamic>;
        if (innerData.containsKey('laso_details') && innerData['laso_details'] is Map<String, dynamic>) {
          final lasoDetails = innerData['laso_details'] as Map<String, dynamic>;
          if (lasoDetails.containsKey('palaces') && lasoDetails['palaces'] is Map<String, dynamic>) {
            return lasoDetails['palaces'] as Map<String, dynamic>;
          }
        }
      }

      return null;
    } catch (e) {
      print('⚠️ [FIND PALACES] Error finding palaces: $e');
      return null;
    }
  }

  /// Extract Cung Mệnh from palaces data
  String? _extractCungMenhFromPalaces(Map<String, dynamic> palaces) {
    try {
      // Find palace with MỆNH function
      for (String key in palaces.keys) {
        final palaceInfo = palaces[key];
        if (palaceInfo is! Map<String, dynamic>) continue;

        final cungChucNang = palaceInfo['cung_chuc_nang']?.toString() ?? '';

        // Check if this palace has MỆNH function
        if (cungChucNang.contains('MỆNH')) {
          // Get first main star name
          final starName = _extractMainStarFromPalace(palaceInfo);
          if (starName.isNotEmpty) {
            return starName;
          }
          return 'Vô chính diệu';
        }
      }
      return 'Vô chính diệu';
    } catch (e) {
      print('❌ [EXTRACT MỆNH] Error: $e');
      return 'Vô chính diệu';
    }
  }

  /// Extract Cung Thân from palaces data
  String? _extractCungThanFromPalaces(Map<String, dynamic> palaces) {
    try {
      // Find palace with (THÂN) indicator
      for (String key in palaces.keys) {
        final palaceInfo = palaces[key];
        if (palaceInfo is! Map<String, dynamic>) continue;

        final cungChucNang = palaceInfo['cung_chuc_nang']?.toString() ?? '';

        // Check if this palace has (THÂN) indicator
        if (cungChucNang.contains('(THÂN)')) {
          // Extract palace name by removing (THÂN)
          String palaceName = cungChucNang.replaceAll('(THÂN)', '').trim();
          if (palaceName.isNotEmpty) {
            return palaceName;
          }
        }
      }
      return 'Mệnh';
    } catch (e) {
      print('❌ [EXTRACT THÂN] Error: $e');
      return 'Mệnh';
    }
  }

  /// Helper method to extract main star name from palace info
  String _extractMainStarFromPalace(Map<String, dynamic> palaceInfo) {
    try {
      final chinhTinh = palaceInfo['chinh_tinh'];
      if (chinhTinh is List && chinhTinh.isNotEmpty) {
        final firstStar = chinhTinh[0];
        if (firstStar is Map<String, dynamic>) {
          final starName = firstStar['name']?.toString() ?? '';
          return starName.trim();
        } else if (firstStar is String) {
          return firstStar.trim();
        }
      }
      return '';
    } catch (e) {
      print('⚠️ [EXTRACT STAR] Error extracting main star: $e');
      return '';
    }
  }

  /// Refresh data to apply new extraction logic
  Future<void> refreshData() async {
    await _loadFromStorage();
  }

  void navigateToAddProfile() {
    Get.snackbar(
      'Thông báo',
      'Chuyển sang màn hình thêm/chỉnh sửa lá số.',
      snackPosition: SnackPosition.BOTTOM,
    );
  }
}

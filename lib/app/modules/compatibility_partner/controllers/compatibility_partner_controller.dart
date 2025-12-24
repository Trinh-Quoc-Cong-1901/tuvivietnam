import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/models/birth_hour.dart';
import '../../../core/services/compatibility_partner_storage_service.dart';
import '../../../core/models/horoscope_api_models.dart';

enum PartnerGender { male, female }

class PartnerPerson {
  final String name;
  final String destiny;
  final String cungThan;
  final String birthDate;
  final String calendarType;
  final String timeRange;
  final PartnerGender gender;

  const PartnerPerson({
    required this.name,
    required this.destiny,
    required this.cungThan,
    required this.birthDate,
    required this.calendarType,
    required this.timeRange,
    required this.gender,
  });
}

class PartnerData {
  final PartnerPerson personOne;
  final PartnerPerson personTwo;
  final String id;

  const PartnerData({
    required this.personOne,
    required this.personTwo,
    required this.id,
  });
}

class CompatibilityPartnerController extends GetxController {
  final CompatibilityPartnerStorageService _storageService =
      CompatibilityPartnerStorageService.instance;

  // Danh sách các đối tác
  final RxList<PartnerData> partnersList = <PartnerData>[].obs;

  // Compatibility với code cũ - hiển thị cặp đầu tiên hoặc default data
  Rx<PartnerPerson> get personOne => (partnersList.isNotEmpty
          ? partnersList.first.personOne
          : const PartnerPerson(
              name: 'Nguyễn Văn Minh',
              destiny: 'Tham Lang',
              cungThan: 'Mệnh',
              birthDate: '15/03/1985',
              calendarType: 'DL',
              timeRange: 'Thìn (7h-9h)',
              gender: PartnerGender.male,
            ))
      .obs;

  Rx<PartnerPerson> get personTwo => (partnersList.isNotEmpty
          ? partnersList.first.personTwo
          : const PartnerPerson(
              name: 'Trần Thanh Hải',
              destiny: 'Thiên Phủ',
              cungThan: 'Tài Bạch',
              birthDate: '22/11/1988',
              calendarType: 'DL',
              timeRange: 'Ngọ (11h-13h)',
              gender: PartnerGender.male,
            ))
      .obs;

  @override
  void onInit() {
    super.onInit();
    _loadFromStorage();
  }

  Future<void> _loadFromStorage() async {
    try {
      final savedList = await _storageService.loadPartnersList();
      if (savedList.isNotEmpty) {
        partnersList.value = savedList
            .map((saved) => PartnerData(
                  personOne: _toPartnerPerson(saved.personOne),
                  personTwo: _toPartnerPerson(saved.personTwo),
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                ))
            .toList();
      } else {
        // Backward compatibility - load old single partner data
        final saved = await _storageService.loadPartnerData();
        if (saved != null) {
          final partnerData = PartnerData(
            personOne: _toPartnerPerson(saved.personOne),
            personTwo: _toPartnerPerson(saved.personTwo),
            id: DateTime.now().millisecondsSinceEpoch.toString(),
          );
          partnersList.add(partnerData);
          // Save to new format
          await _savePartnersListToStorage();
        }
      }
    } catch (e) {
      print('❌ Error loading partner data: $e');
    }
  }

  Future<void> applySavedPartnerData(SavedPartnerData data) async {
    final newPartner = PartnerData(
      personOne: _toPartnerPerson(data.personOne),
      personTwo: _toPartnerPerson(data.personTwo),
      id: DateTime.now().millisecondsSinceEpoch.toString(),
    );
    partnersList.add(newPartner);
    await _savePartnersListToStorage();
  }

  Future<void> _savePartnersListToStorage() async {
    try {
      final savedDataList = partnersList
          .map((partner) => SavedPartnerData(
                personOne: _toSavedPartnerPerson(partner.personOne),
                personTwo: _toSavedPartnerPerson(partner.personTwo),
              ))
          .toList();
      await _storageService.savePartnersList(savedDataList);
    } catch (e) {
      print('❌ Error saving partners list: $e');
    }
  }

  SavedPartnerPerson _toSavedPartnerPerson(PartnerPerson person) {
    return SavedPartnerPerson(
      name: person.name,
      destiny: person.destiny,
      cungThan: person.cungThan,
      birthDate: _parseDate(person.birthDate),
      isLunar: person.calendarType == 'AL',
      birthHour: person.timeRange,
      gender: person.gender == PartnerGender.female ? 'Nữ' : 'Nam',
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

  Future<void> removePartnerAt(int index) async {
    if (index >= 0 && index < partnersList.length) {
      partnersList.removeAt(index);
      await _savePartnersListToStorage();
    }
  }

  PartnerPerson _toPartnerPerson(SavedPartnerPerson data) {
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

    print('🔮 [PARTNER] ${data.name}: Extracted destiny=$extractedDestiny, cungThan=$extractedCungThan');

    return PartnerPerson(
      name: data.name,
      destiny: finalDestiny,
      cungThan: finalCungThan,
      birthDate: _formatDate(data.birthDate),
      calendarType: data.isLunar ? 'AL' : 'DL',
      timeRange: timeRange,
      gender: data.gender == 'Nữ' ? PartnerGender.female : PartnerGender.male,
    );
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();
    return '$day/$month/$year';
  }

  Color getGenderColor(PartnerGender gender) {
    return gender == PartnerGender.female
        ? AppColors.textFemale
        : AppColors.textMale;
  }

  Color getBackgroundColor(PartnerGender gender) {
    return gender == PartnerGender.female
        ? AppColors.backgroundPink
        : AppColors.backgroundGreen;
  }

  Color getBorderColor(PartnerGender gender) {
    return gender == PartnerGender.female
        ? AppColors.borderFemale
        : AppColors.borderMale;
  }

  String getGenderLabel(PartnerGender gender) {
    return gender == PartnerGender.female ? 'Nữ' : 'Nam';
  }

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
      'Chuyển sang màn hình thêm/chỉnh sửa lá số đối tác.',
      snackPosition: SnackPosition.BOTTOM,
    );
  }
}
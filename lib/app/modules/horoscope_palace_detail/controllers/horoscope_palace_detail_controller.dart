import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../horoscope/controllers/horoscope_controller.dart';
import '../../../core/widgets/custom_dropdown_dialog.dart';
import '../../../core/controllers/premium_controller.dart';
import '../../../core/services/horoscope_premium_service.dart';


class HoroscopePalaceDetailController extends GetxController {
  // Data from previous screen
  final Rx<Map<String, dynamic>?> horoscopeData = Rx<Map<String, dynamic>?>(null);
  final RxString palaceName = 'Chi tiết cung'.obs;
  final RxString name = ''.obs;
  final RxString birthDate = ''.obs;
  final RxString birthHour = ''.obs;
  final RxString gender = ''.obs;
  final RxString birthPlace = ''.obs;
  final RxString viewYear = ''.obs;
  final RxString source = ''.obs;
  final RxBool isPremiumAccess = false.obs;
  final RxBool isPremiumAccessSet = false.obs;
  final RxBool isUnlockingPremium = false.obs;

  // Horoscope image data
  final RxString imageUrl = ''.obs;
  final RxString localImagePath = ''.obs;

  // Palace specific data
  Map<String, dynamic>? palaceData;

  // Content state
  final RxBool isLoadingInterpretation = false.obs;
  final RxString interpretationContent = ''.obs;
  final Rx<String?> interpretationError = Rx<String?>(null);

  // Pagination (1-15 pages, no overview)
  final RxInt currentPage = 1.obs;
  late ScrollController scrollController;

  @override
  void onInit() {
    super.onInit();
    scrollController = ScrollController();
    _initializeFromArguments();
    _updatePageData();
    _loadContent();
  }

  @override
  void onClose() {
    scrollController.dispose();
    super.onClose();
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
      source.value = arguments['source'] as String? ?? '';
      if (arguments.containsKey('isPremiumAccess')) {
        isPremiumAccessSet.value = true;
        isPremiumAccess.value = arguments['isPremiumAccess'] as bool? ?? false;
      }

      // Initialize image data
      imageUrl.value = arguments['imageUrl'] as String? ?? '';
      localImagePath.value = arguments['localImagePath'] as String? ?? '';

      // Always set page number from arguments if provided
      if (arguments.containsKey('pageNumber')) {
        final pageNumber = arguments['pageNumber'] as int;
        // Adjust page number since we removed overview page
        if (pageNumber > 1) {
          currentPage.value = pageNumber - 1; // Shift down by 1
        } else {
          currentPage.value = 1; // Start from Cung Mệnh
        }
      }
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

  void _loadContent() {
    // Simulate loading content
    isLoadingInterpretation.value = true;
    interpretationError.value = null;

    // Simulate API call delay
    Future.delayed(const Duration(seconds: 2), () {
      // Mock content based on palace name
      String mockContent = _getMockContent();

      interpretationContent.value = mockContent;
      isLoadingInterpretation.value = false;
    });
  }

  String _getMockContent() {
    if (palaceName.value.contains('Mệnh')) {
      return '''
# Cung Mệnh - ${name.value}

## Tính cách tổng quát
Người có cung Mệnh tại cung này thường có tính cách mạnh mẽ, quyết đoán và có khả năng lãnh đạo tốt. Bạn là người có tham vọng lớn và luôn hướng tới những mục tiêu cao xa.

## Sự nghiệp
Trong công việc, bạn thích được làm chủ và điều hành. Khả năng tổ chức và quản lý của bạn rất xuất sắc. Những nghề nghiệp phù hợp bao gồm:
- Lãnh đạo doanh nghiệp
- Quản lý cấp cao
- Chính trị gia
- Luật sư

## Tình duyên
Trong tình cảm, bạn là người chân thành và trung thành. Tuy nhiên, đôi khi bạn có thể hơi khó tính và muốn mọi thứ phải theo ý mình.

## Sức khỏe
Cần chú ý đến hệ tim mạch và tránh căng thẳng quá mức. Nên tập thể dục đều đặn và duy trì chế độ ăn uống lành mạnh.

## Lời khuyên
Hãy học cách lắng nghe người khác nhiều hơn và không quá cứng nhắc trong cách xử lý vấn đề. Sự linh hoạt sẽ giúp bạn thành công hơn.
''';
    } else if (palaceName.value.contains('Tiểu Vận')) {
      return '''
# Tiểu Vận ${DateTime.now().year} - ${name.value}

## Tổng quan năm ${DateTime.now().year}
Năm này là một năm quan trọng trong cuộc đời bạn. Nhiều cơ hội và thách thức sẽ xuất hiện.

## Sự nghiệp và tài chính
- Tháng 1-3: Khởi đầu thuận lợi, có cơ hội thăng tiến
- Tháng 4-6: Cần thận trọng trong đầu tư và các quyết định quan trọng
- Tháng 7-9: Thời kỳ phát triển mạnh, thu nhập tăng
- Tháng 10-12: Cần tích lũy và chuẩn bị cho năm sau

## Tình duyên và gia đình
Mối quan hệ gia đình hòa thuận. Đối với người độc thân, có cơ hội gặp được người phù hợp vào cuối năm.

## Sức khỏe
Sức khỏe tổng thể tốt, nhưng cần chú ý nghỉ ngơi hợp lý và không làm việc quá sức.
''';
    } else if (palaceName.value.contains('Đại Vận')) {
      return '''
# Đại Vận 10 năm - ${name.value}

## Giai đoạn ${DateTime.now().year}-${DateTime.now().year + 10}
Đây là một giai đoạn quan trọng trong cuộc đời bạn với nhiều biến động và cơ hội phát triển.

## Năm 1-3: Giai đoạn khởi đầu
- Cần chuẩn bị kỹ lưỡng cho những thay đổi lớn
- Tập trung xây dựng nền tảng vững chắc
- Học hỏi và phát triển bản thân

## Năm 4-7: Giai đoạn phát triển
- Thời kỳ đỉnh cao của sự nghiệp
- Cơ hội thăng tiến và mở rộng kinh doanh
- Tài chính ổn định và tăng trưởng

## Năm 8-10: Giai đoạn ổn định
- Đạt được những mục tiêu đã đề ra
- Cần chuẩn bị cho giai đoạn vận mới
- Truyền đạt kinh nghiệm cho thế hệ sau
''';
    } else if (palaceName.value.contains('Lời Khuyên')) {
      return '''
# Lời khuyên cho ${name.value}

## Phát triển bản thân
- Luôn học hỏi và cập nhật kiến thức mới
- Rèn luyện sự kiên nhẫn và bình tĩnh
- Phát triển kỹ năng giao tiếp và lãnh đạo

## Mối quan hệ xã hội
- Mở rộng mạng lưới quan hệ một cách chân thành
- Giúp đỡ người khác khi có thể
- Duy trì mối quan hệ tốt với gia đình và bạn bè

## Sự nghiệp
- Đặt mục tiêu rõ ràng và lập kế hoạch chi tiết
- Không ngại thay đổi khi cần thiết
- Tận dụng cơ hội khi nó đến

## Sức khỏe
- Duy trì lối sống lành mạnh
- Tập thể dục đều đặn
- Cân bằng giữa công việc và nghỉ ngơi

## Tài chính
- Quản lý tài chính một cách thông minh
- Đầu tư dài hạn và tránh rủi ro không cần thiết
- Có quỹ dự phòng cho những tình huống bất ngờ
''';
    }

    return '''
# ${palaceName.value}

## Luận giải chi tiết

Đây là luận giải chi tiết cho ${palaceName.value} trong lá số tử vi của ${name.value}.

### Đặc điểm chung
Cung này ảnh hưởng đến nhiều khía cạnh quan trọng trong cuộc sống của bạn.

### Ý nghĩa
Những thông tin quan trọng về cung này sẽ được hiển thị tại đây.

### Lời khuyên
Dựa trên phân tích của cung này, chúng tôi có một số lời khuyên dành cho bạn.
''';
  }

  void retryLoadContent() {
    _loadContent();
  }

  void handleBackNavigation() {
    if (source.value == 'detail') {
      // From horoscope_detail -> navigate to horoscope_interpretation
      Get.toNamed('/horoscope-interpretation', arguments: {
        'horoscopeData': horoscopeData.value,
        'name': name.value,
        'birthDate': birthDate.value,
        'birthHour': birthHour.value,
        'gender': gender.value,
        'birthPlace': birthPlace.value,
        'viewYear': viewYear.value,
        'imageUrl': imageUrl.value,
        'localImagePath': localImagePath.value,
        'isPremiumAccess': isPremiumAccess.value,
      });
    } else if (source.value == 'interpretation') {
      // From horoscope_interpretation -> use Get.back()
      Get.back();
    } else {
      // Default back navigation
      Get.back();
    }
  }

  Future<void> unlockPremiumForSheet() async {
    if (isPremiumAccess.value || isUnlockingPremium.value) {
      return;
    }

    isUnlockingPremium.value = true;
    try {
      final premiumController = PremiumController.instance;
      if (premiumController.hasPremiumLifetime) {
        isPremiumAccessSet.value = true;
        isPremiumAccess.value = true;
        return;
      }

      if (premiumController.horoscopeSheetsCount <= 0) {
        return;
      }

      final apiSuccess = await _mockUsePremiumApi();
      if (!apiSuccess) {
        return;
      }

      final used = await premiumController.useHoroscopeSheet();
      if (!used) {
        return;
      }

      await HoroscopePremiumService.instance.markSheetAsPremium(name.value);
      isPremiumAccessSet.value = true;
      isPremiumAccess.value = true;
      _loadContent();
    } finally {
      isUnlockingPremium.value = false;
    }
  }

  Future<bool> _mockUsePremiumApi() async {
    await Future.delayed(const Duration(milliseconds: 600));
    return true;
  }

  // Pagination methods
  bool canGoPrevious() => currentPage.value > 1;
  bool canGoNext() => currentPage.value < 15;

  void navigateToPreviousPage() {
    if (canGoPrevious()) {
      currentPage.value--;
      _updatePageData();
      _scrollToTop();
      _loadContent();
    }
  }

  void navigateToNextPage() {
    if (canGoNext()) {
      currentPage.value++;
      _updatePageData();
      _scrollToTop();
      _loadContent();
    }
  }

  void _scrollToTop() {
    if (scrollController.hasClients) {
      scrollController.animateTo(
        0.0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _updatePageData() {
    if (currentPage.value >= 1 && currentPage.value <= 12) {
      // Palace pages (1-12)
      final pageToName = {
        1: 'Cung Mệnh',
        2: 'Cung Huynh Đệ',
        3: 'Cung Phúc Đức',
        4: 'Cung Tài Bạch',
        5: 'Cung Quan Lộc',
        6: 'Cung Tật Ách',
        7: 'Cung Phu Thê',
        8: 'Cung Phụ Mẫu',
        9: 'Cung Tử Tức',
        10: 'Cung Điền Trạch',
        11: 'Cung Nô Bộc',
        12: 'Cung Thiên Di',
      };
      palaceName.value = pageToName[currentPage.value] ?? 'Chi tiết cung';

      // Extract palace data for current palace
      palaceData = _getPalaceDataFromHoroscope(palaceName.value);
    } else if (currentPage.value == 13) {
      palaceName.value = 'Tiểu Vận';
      palaceData = null;
    } else if (currentPage.value == 14) {
      palaceName.value = 'Đại Vận';
      palaceData = null;
    } else if (currentPage.value == 15) {
      palaceName.value = 'Lời Khuyên';
      palaceData = null;
    }
  }

  String getInterpretationTitle() {
    if (currentPage.value >= 1 && currentPage.value <= 12) {
      return 'Luận giải ${palaceName.value}';
    } else if (currentPage.value == 13) {
      return 'Tiểu Vận ${DateTime.now().year}';
    } else if (currentPage.value == 14) {
      return 'Đại Vận 10 năm';
    } else if (currentPage.value == 15) {
      return 'Lời khuyên cho bạn';
    }
    return 'Luận giải lá số';
  }

  void showPageSelectionDialog() {
    final items = [
      DropdownItem(title: '1. Cung Mệnh', value: 1),
      DropdownItem(title: '2. Cung Huynh Đệ', value: 2),
      DropdownItem(title: '3. Cung Phúc Đức', value: 3),
      DropdownItem(title: '4. Cung Tài Bạch', value: 4),
      DropdownItem(title: '5. Cung Quan Lộc', value: 5),
      DropdownItem(title: '6. Cung Tật Ách', value: 6),
      DropdownItem(title: '7. Cung Phu Thê', value: 7),
      DropdownItem(title: '8. Cung Phụ Mẫu', value: 8),
      DropdownItem(title: '9. Cung Tử Tức', value: 9),
      DropdownItem(title: '10. Cung Điền Trạch', value: 10),
      DropdownItem(title: '11. Cung Nô Bộc', value: 11),
      DropdownItem(title: '12. Cung Thiên Di', value: 12),
      DropdownItem(title: '13. Tiểu Vận', value: 13),
      DropdownItem(title: '14. Đại Vận', value: 14),
      DropdownItem(title: '15. Lời Khuyên', value: 15),
    ];

    CustomDropdownDialog.show(
      items: items,
      currentValue: currentPage.value,
      title: '', // Empty title since we don't need header
      onItemSelected: (value) {
        currentPage.value = value;
        _updatePageData();
        _scrollToTop();
        _loadContent();
      },
      top: 490.h,
      left: 64.w,
      right: 64.w,
      maxHeight: 200.h,
    );
  }

  // Create horoscope sheet object for ActiveSheetCard
  HoroscopeSheet getHoroscopeSheet() {
    return HoroscopeSheet(
      id: 'palace-detail-sheet',
      title: 'Lá số chi tiết',
      name: name.value.isNotEmpty ? name.value : 'Người dùng',
      birthDate: birthDate.value,
      calendarType: 'DL', // Default to Dương lịch
      timeRange: birthHour.value.isNotEmpty ? birthHour.value : 'Tý (23h - 1h)',
      destiny: 'Thiên Phủ', // Mock destiny
      body: 'Liêm Trinh', // Mock body palace
      gender: gender.value == 'Nữ' ? HoroscopeGender.female : HoroscopeGender.male,
    );
  }

  String getGenderLabel() {
    final genderEnum = gender.value == 'Nữ' ? HoroscopeGender.female : HoroscopeGender.male;
    return genderEnum == HoroscopeGender.female ? 'Nữ' : 'Nam';
  }

  // ===================
  // PALACE DATA METHODS
  // ===================

  /// Get palace data from horoscope data (supports both old and new structure)
  Map<String, dynamic>? _getPalaceDataFromHoroscope(String palaceName) {
    try {
      debugPrint('🔍 Getting data for palace: $palaceName');

      if (horoscopeData.value == null) {
        debugPrint('❌ HoroscopeData is empty');
        return null;
      }

      // Debug: Print actual horoscope data structure
      final rootData = horoscopeData.value!;
      debugPrint('📊 HoroscopeData root keys: ${rootData.keys.toList()}');

      // Direct structure: root has 'palaces' field directly
      final palaces = rootData['palaces'];
      if (palaces == null || palaces is! Map<String, dynamic>) {
        debugPrint('❌ No palaces field or invalid type');
        return null;
      }

      debugPrint('✅ Found palaces with ${palaces.length} entries');

      // Search for matching palace using the function name
      final searchKey = palaceName.replaceAll('Cung ', '').toUpperCase();
      debugPrint('🎯 Searching for: $searchKey');

      for (String key in palaces.keys) {
        try {
          final palaceInfo = palaces[key];
          if (palaceInfo is! Map<String, dynamic>) continue;

          final cungChucNang = palaceInfo['cung_chuc_nang']?.toString() ?? '';

          if (cungChucNang.toUpperCase().contains(searchKey)) {
            debugPrint('✅ Found match: $key -> $cungChucNang');
            return Map<String, dynamic>.from(palaceInfo);
          }
        } catch (e) {
          debugPrint('⚠️ Error processing palace $key: $e');
          continue;
        }
      }

      // Debug: show available palaces
      debugPrint('❌ No match found. Available:');
      palaces.forEach((key, value) {
        if (value is Map<String, dynamic>) {
          final cungChucNang = value['cung_chuc_nang']?.toString() ?? '';
          debugPrint('  $key: $cungChucNang');
        }
      });

      return null;
    } catch (e, stackTrace) {
      debugPrint('💥 Exception in _getPalaceDataFromHoroscope: $e');
      debugPrint('Stack trace: $stackTrace');
      return null;
    }
  }

  /// Get palace position (can chi)
  String getPalacePosition() {
    try {
      final canChi = palaceData?['can_chi_cung']?.toString() ?? '';
      if (canChi.isNotEmpty) {
        // Format "Mậu.Tý" to "M.Tý" (abbreviate the can)
        final parts = canChi.split('.');
        if (parts.length == 2) {
          final canAbbrev = _getCanAbbreviation(parts[0]);
          return '$canAbbrev.${parts[1]}';
        }
        return canChi;
      }

      // For demo purposes, return sample data based on palace
      if (palaceName.value == 'Cung Mệnh') {
        return 'N.Thân';
      }
      return '';
    } catch (e) {
      return '';
    }
  }

  /// Get can abbreviation
  String _getCanAbbreviation(String can) {
    const canMap = {
      'Giáp': 'G',
      'Ất': 'Ấ',
      'Bính': 'B',
      'Đinh': 'Đ',
      'Mậu': 'M',
      'Kỷ': 'K',
      'Canh': 'C',
      'Tân': 'T',
      'Nhâm': 'N',
      'Quý': 'Q',
    };
    return canMap[can] ?? can;
  }

  /// Get palace function with body palace indicator
  String getPalaceFunction() {
    try {
      // Try new structure first (cung_chuc_nang)
      String function = palaceData?['cung_chuc_nang']?.toString() ?? '';

      // Fallback to old structure (chuc_nang)
      if (function.isEmpty) {
        function = palaceData?['chuc_nang']?.toString() ?? '';
      }

      // Remove (THÂN) indicator if present and return clean function name
      if (function.isNotEmpty) {
        return function.replaceAll('(THÂN)', '').trim().toUpperCase();
      }

      return palaceName.value.replaceAll('Cung ', '').toUpperCase();
    } catch (e) {
      return palaceName.value.replaceAll('Cung ', '').toUpperCase();
    }
  }

  /// Get earthly branch (dv_chuc_nang - matching lich-am)
  String getEarthlyBranch() {
    try {
      return palaceData?['dv_chuc_nang']?.toString() ?? '';
    } catch (e) {
      return '';
    }
  }

  /// Get palace number
  String getPalaceNumber() {
    try {
      return palaceData?['dai_van']?.toString() ?? '';
    } catch (e) {
      return '';
    }
  }

  /// Check if this is a body palace
  bool isBodyPalace() {
    try {
      // Try new structure first (cung_chuc_nang contains "(THÂN)")
      String function = palaceData?['cung_chuc_nang']?.toString() ?? '';
      if (function.contains('(THÂN)')) {
        return true;
      }

      // Fallback to old structure (than_cung boolean)
      return palaceData?['than_cung'] == true;
    } catch (e) {
      return false;
    }
  }

  /// Get main star display
  String getMainStarDisplay() {
    try {
      final mainStars = palaceData?['chinh_tinh'];
      if (mainStars is List && mainStars.isNotEmpty) {
        final firstStar = mainStars[0];
        if (firstStar is Map) {
          String starName = firstStar['name']?.toString() ?? '';
          String brightness = firstStar['bright']?.toString() ?? '';
          if (brightness.isNotEmpty && brightness != 'null' && brightness.toLowerCase() != 'null') {
            return '$starName ($brightness)';
          }
          return starName;
        }
      }
      return '';
    } catch (e) {
      debugPrint('Error getting main star: $e');
      return '';
    }
  }

  /// Get main star data for color mapping
  Map<String, dynamic>? getMainStarData() {
    try {
      final mainStars = palaceData?['chinh_tinh'];
      if (mainStars is List && mainStars.isNotEmpty) {
        final firstStar = mainStars[0];
        if (firstStar is Map) {
          return Map<String, dynamic>.from(firstStar);
        }
      }
      return null;
    } catch (e) {
      debugPrint('Error getting main star data: $e');
      return null;
    }
  }

  /// Get left column stars (phu_tinh_cat)
  List<Map<String, dynamic>> getLeftStars() {
    try {
      final phuTinhCat = palaceData?['phu_tinh_cat'];
      if (phuTinhCat is List) {
        return phuTinhCat
            .whereType<Map>()
            .map((star) {
              // Convert to our expected format with 'ten' key for compatibility with view
              return <String, dynamic>{
                'ten': star['name']?.toString() ?? '',
                'loai': 'cat', // Mark as good star for green color
                'name': star['name'], // Keep original for reference
                'bright': star['bright'],
                'class': star['class'],
                'hanh': star['hanh'], // Add hanh for color mapping
              };
            })
            .where((star) => star['ten']?.toString().isNotEmpty ?? false)
            .toList();
      }
      return [];
    } catch (e) {
      debugPrint('Error getting left stars: $e');
      return [];
    }
  }

  /// Get right column stars (phu_tinh_sat + special)
  List<Map<String, dynamic>> getRightStars() {
    try {
      final result = <Map<String, dynamic>>[];

      // Add phu_tinh_sat (bad stars)
      final phuTinhSat = palaceData?['phu_tinh_sat'];
      if (phuTinhSat is List) {
        result.addAll(
          phuTinhSat
              .whereType<Map>()
              .map((star) {
                // Convert to our expected format with 'ten' key for compatibility with view
                return <String, dynamic>{
                  'ten': star['name']?.toString() ?? '',
                  'loai': 'sat', // Mark as bad star for red color
                  'name': star['name'], // Keep original for reference
                  'bright': star['bright'],
                  'class': star['class'],
                  'hanh': star['hanh'], // Add hanh for color mapping
                };
              })
              .where((star) => star['ten']?.toString().isNotEmpty ?? false),
        );
      }

      // Add special stars
      final special = palaceData?['special'];
      if (special is List) {
        result.addAll(
          special
              .whereType<Map>()
              .map((star) {
                return <String, dynamic>{
                  'ten': star['name']?.toString() ?? '',
                  'loai': 'special', // Mark as special for default color
                  'name': star['name'], // Keep original for reference
                  'bright': star['bright'],
                  'class': star['class'],
                  'hanh': star['hanh'], // Add hanh for color mapping
                };
              })
              .where((star) => star['ten']?.toString().isNotEmpty ?? false),
        );
      }

      return result;
    } catch (e) {
      debugPrint('Error getting right stars: $e');
      return [];
    }
  }

  /// Get additional info (vong_trang_sinh - matching lich-am)
  String getAdditionalInfo() {
    try {
      return palaceData?['vong_trang_sinh']?.toString() ?? '';
    } catch (e) {
      debugPrint('Error getting additional info: $e');
      return '';
    }
  }

  /// Get month number (thang_am - matching lich-am)
  String getMonthNumber() {
    try {
      final thangAm = palaceData?['thang_am']?.toString() ?? '';
      if (thangAm.isNotEmpty) {
        return 'th.$thangAm';
      }
      return '';
    } catch (e) {
      return '';
    }
  }
}

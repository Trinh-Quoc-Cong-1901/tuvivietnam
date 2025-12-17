import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../horoscope/controllers/horoscope_controller.dart';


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
      });
    } else if (source.value == 'interpretation') {
      // From horoscope_interpretation -> use Get.back()
      Get.back();
    } else {
      // Default back navigation
      Get.back();
    }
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
    } else if (currentPage.value == 13) {
      palaceName.value = 'Tiểu Vận';
    } else if (currentPage.value == 14) {
      palaceName.value = 'Đại Vận';
    } else if (currentPage.value == 15) {
      palaceName.value = 'Lời Khuyên';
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
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Container(
          padding: EdgeInsets.all(20.w),
          constraints: BoxConstraints(maxHeight: 400.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Chọn trang',
                style: TextStyle(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 16.h),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      _buildPageOption(1, 'Cung Mệnh'),
                      _buildPageOption(2, 'Cung Huynh Đệ'),
                      _buildPageOption(3, 'Cung Phúc Đức'),
                      _buildPageOption(4, 'Cung Tài Bạch'),
                      _buildPageOption(5, 'Cung Quan Lộc'),
                      _buildPageOption(6, 'Cung Tật Ách'),
                      _buildPageOption(7, 'Cung Phu Thê'),
                      _buildPageOption(8, 'Cung Phụ Mẫu'),
                      _buildPageOption(9, 'Cung Tử Tức'),
                      _buildPageOption(10, 'Cung Điền Trạch'),
                      _buildPageOption(11, 'Cung Nô Bộc'),
                      _buildPageOption(12, 'Cung Thiên Di'),
                      _buildPageOption(13, 'Tiểu Vận'),
                      _buildPageOption(14, 'Đại Vận'),
                      _buildPageOption(15, 'Lời Khuyên'),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPageOption(int pageNumber, String title) {
    return Obx(() => ListTile(
      leading: Container(
        width: 32.w,
        height: 32.h,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: currentPage.value == pageNumber
            ? const Color(0xFF437AEE)
            : Colors.grey[200],
        ),
        child: Center(
          child: Text(
            pageNumber.toString(),
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
              color: currentPage.value == pageNumber
                ? Colors.white
                : Colors.grey[600],
            ),
          ),
        ),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 16.sp,
          fontWeight: currentPage.value == pageNumber
            ? FontWeight.w600
            : FontWeight.w400,
          color: currentPage.value == pageNumber
            ? const Color(0xFF437AEE)
            : Colors.black,
        ),
      ),
      onTap: () {
        currentPage.value = pageNumber;
        _updatePageData();
        _scrollToTop();
        _loadContent();
        Get.back(); // Close dialog
      },
    ));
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
}
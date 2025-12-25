import 'package:get/get.dart';
import '../../../core/services/compatibility_couple_storage_service.dart';
import '../../../core/services/compatibility_partner_storage_service.dart';

class CompatibilityOverviewController extends GetxController {
  final RxString compatibilityType = 'couple'.obs;
  final RxnInt selectedIndex = RxnInt();
  final RxString person1ImageUrl = ''.obs;
  final RxString person2ImageUrl = ''.obs;

  final CompatibilityCoupleStorageService _coupleStorageService =
      CompatibilityCoupleStorageService.instance;
  final CompatibilityPartnerStorageService _partnerStorageService =
      CompatibilityPartnerStorageService.instance;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>?;
    if (args?['type'] == 'partner') {
      compatibilityType.value = 'partner';
    }
    if (args?['index'] is int) {
      selectedIndex.value = args?['index'] as int;
    }
    _loadSelectedImages();
  }

  void navigateToDetail(int sectionIndex) {
    Get.toNamed(
      '/compatibility-detail',
      arguments: {
        'initialIndex': sectionIndex,
        'type': compatibilityType.value,
        'index': selectedIndex.value,
      },
    );
  }

  List<Map<String, dynamic>> get categories {
    if (compatibilityType.value == 'partner') {
      return [
        {
          'image': 'assets/images/tinhcachcuanhau.png',
          'title': 'Tính cách của nhau',
          'subtitle': 'Đánh giá cảm xúc, mức độ gắn kết',
          'index': 1,
        },
        {
          'image': 'assets/images/phongcachlamviec.png',
          'title': 'Phong cách làm việc',
          'subtitle': 'Cách hai bạn tác động lên cuộc sống của nhau',
          'index': 2,
        },
        {
          'image': 'assets/images/lasotuvi/cungtaibach.png',
          'title': 'Tài vận và tài chính',
          'subtitle': 'Xem sự hỗ trợ, bổ sung và ảnh hưởng của mỗi người',
          'index': 3,
        },
        {
          'image': 'assets/images/lasotuvi/cungphucduc.png',
          'title': 'Độ tin cậy và nhân duyên',
          'subtitle': 'Phân tích sự ổn định, cách xây dựng tổ ấm',
          'index': 4,
        },
        {
          'image': 'assets/images/thoivan.png',
          'title': 'Thời vận',
          'subtitle': 'Đường con cái, sự phù hợp trong việc nuôi dạy',
          'index': 5,
        },
      ];
    }

    return [
      {
        'image': 'assets/images/lasotuvi/cungphuthe.png',
        'title': 'Tình cảm & duyên phận',
        'subtitle': 'Đánh giá cảm xúc, mức độ gắn kết',
        'index': 1,
      },
      {
        'image': 'assets/images/lasotuvi/cungphumau.png',
        'title': 'Phong cách làm việc',
        'subtitle': 'Cách hai bạn tác động lên cuộc sống của nhau',
        'index': 2,
      },
      {
        'image': 'assets/images/lasotuvi/cungtaibach.png',
        'title': 'Sự nghiệp & tài chính',
        'subtitle': 'Xem sự hỗ trợ, bổ sung và ảnh hưởng của mỗi người',
        'index': 3,
      },
      {
        'image': 'assets/images/lasotuvi/cungphucduc.png',
        'title': 'Gia đạo & đời sống chung',
        'subtitle': 'Phân tích sự ổn định, cách xây dựng tổ ấm',
        'index': 4,
      },
      {
        'image': 'assets/images/lasotuvi/cungtutuc.png',
        'title': 'Duyên con cái',
        'subtitle': 'Đường con cái, sự phù hợp trong việc nuôi dạy',
        'index': 5,
      },
      {
        'image': 'assets/images/lasotuvi/cungquanloc.png',
        'title': 'Nghiệp duyên & hậu vận',
        'subtitle': 'Xem mối quan hệ là phúc hay nghiệp',
        'index': 6,
      },
    ];
  }

  Future<void> _loadSelectedImages() async {
    try {
      if (compatibilityType.value == 'partner') {
        final list = await _partnerStorageService.loadPartnersList();
        SavedPartnerData? data;
        final index = selectedIndex.value;
        if (index != null && index >= 0 && index < list.length) {
          data = list[index];
        } else if (list.isNotEmpty) {
          data = list.last;
        } else {
          data = await _partnerStorageService.loadPartnerData();
        }

        if (data != null) {
          person1ImageUrl.value =
              data.personOne.imageUrl ?? data.personOne.horoscopeData?.imageUrl ?? '';
          person2ImageUrl.value =
              data.personTwo.imageUrl ?? data.personTwo.horoscopeData?.imageUrl ?? '';
        }
      } else {
        final list = await _coupleStorageService.loadCouplesList();
        SavedCoupleData? data;
        final index = selectedIndex.value;
        if (index != null && index >= 0 && index < list.length) {
          data = list[index];
        } else if (list.isNotEmpty) {
          data = list.last;
        } else {
          data = await _coupleStorageService.loadCoupleData();
        }

        if (data != null) {
          person1ImageUrl.value =
              data.personOne.imageUrl ?? data.personOne.horoscopeData?.imageUrl ?? '';
          person2ImageUrl.value =
              data.personTwo.imageUrl ?? data.personTwo.horoscopeData?.imageUrl ?? '';
        }
      }
    } catch (e) {
      print('❌ Error loading compatibility images: $e');
    }
  }
}

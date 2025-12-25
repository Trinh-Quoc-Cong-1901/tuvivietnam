import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/services/storage_service.dart';
import '../../../routes/app_pages.dart';
import '../../utilities/controllers/utilities_controller.dart';

/// Model cho mỗi item ngày tốt
class GoodDayItem {
  final String id;
  final String assetPath;
  final String title;
  final String description;
  final bool isPinned;

  GoodDayItem({
    required this.id,
    required this.assetPath,
    required this.title,
    required this.description,
    this.isPinned = false,
  });

  GoodDayItem copyWith({
    String? id,
    String? assetPath,
    String? title,
    String? description,
    bool? isPinned,
  }) {
    return GoodDayItem(
      id: id ?? this.id,
      assetPath: assetPath ?? this.assetPath,
      title: title ?? this.title,
      description: description ?? this.description,
      isPinned: isPinned ?? this.isPinned,
    );
  }
}

/// Controller cho màn hình Good Days Detail
class GoodDaysDetailController extends GetxController {
  static GoodDaysDetailController get to => Get.find();

  static const int _minPinned = 2;
  static const int _maxPinned = 7;

  // Observable lists
  final RxList<GoodDayItem> _allGoodDays = <GoodDayItem>[].obs;
  final RxList<GoodDayItem> _pinnedGoodDays = <GoodDayItem>[].obs;
  final RxBool _isEditing = false.obs;

  // Getters
  List<GoodDayItem> get allGoodDays => _allGoodDays;
  List<GoodDayItem> get pinnedGoodDays => _pinnedGoodDays;
  bool get isEditing => _isEditing.value;

  int get pinnedCount => _pinnedGoodDays.length;

  @override
  void onInit() {
    super.onInit();
    _initializeGoodDays();
  }

  /// Khởi tạo danh sách ngày tốt
  void _initializeGoodDays() {
    final List<GoodDayItem> initialData = [
      // Danh sách được ghim
      GoodDayItem(
        id: 'tot',
        assetPath: 'assets/icons/tot.png',
        title: 'Xem ngày\ntốt',
        description: 'Ngày tốt tổng quát',
        isPinned: true,
      ),
      GoodDayItem(
        id: 'kethon',
        assetPath: 'assets/icons/kethon.png',
        title: 'Xem ngày\nkết hôn',
        description: 'Ngày tốt để kết hôn',
        isPinned: true,
      ),
      GoodDayItem(
        id: 'damngo',
        assetPath: 'assets/icons/damngo.png',
        title: 'Xem ngày\ndạm ngõ',
        description: 'Ngày tốt để dạm ngõ',
        isPinned: true,
      ),
      GoodDayItem(
        id: 'dongtho',
        assetPath: 'assets/icons/sangcat.png',
        title: 'Xem ngày\nđộng thổ',
        description: 'Ngày tốt để khởi công',
        isPinned: true,
      ),
      GoodDayItem(
        id: 'xuathanh',
        assetPath: 'assets/icons/xuathanh.png',
        title: 'Xem ngày\nxuất hành',
        description: 'Ngày tốt để đi xa',
        isPinned: true,
      ),
      GoodDayItem(
        id: 'nhaptrach',
        assetPath: 'assets/icons/nhaptrach.png',
        title: 'Xem ngày\nnhập trạch',
        description: 'Ngày tốt để chuyển nhà',
        isPinned: true,
      ),
      GoodDayItem(
        id: 'muaxe',
        assetPath: 'assets/icons/muaxe.png',
        title: 'Xem ngày\nmua xe',
        description: 'Ngày tốt để mua xe',
        isPinned: true,
      ),
      GoodDayItem(
        id: 'muanha',
        assetPath: 'assets/icons/muanha.png',
        title: 'Xem ngày\nmua nhà',
        description: 'Ngày tốt để mua nhà',
      ),

      // Tất cả ngày may - hàng 1
      GoodDayItem(
        id: 'trantrach',
        assetPath: 'assets/icons/trantrach.png',
        title: 'Xem ngày\ntrấn trạch',
        description: 'Ngày tốt để trấn trạch',
      ),
      GoodDayItem(
        id: 'lamgiayto',
        assetPath: 'assets/icons/lamgiayto.png',
        title: 'Xem ngày\nlàm giấy tờ',
        description: 'Ngày tốt để làm giấy tờ',
      ),
      GoodDayItem(
        id: 'khaitruong',
        assetPath: 'assets/icons/khaitruong.png',
        title: 'Xem ngày\nkhai trương',
        description: 'Ngày tốt để khai trương',
      ),
      GoodDayItem(
        id: 'kyhopdong',
        assetPath: 'assets/icons/kyhopdong.png',
        title: 'Xem ngày\nký hợp đồng',
        description: 'Ngày tốt để ký hợp đồng',
      ),

      // Hàng 2
      GoodDayItem(
        id: 'sangcat',
        assetPath: 'assets/icons/sangcat.png',
        title: 'Xem ngày\nsang cát',
        description: 'Ngày tốt để sang cát',
      ),
      GoodDayItem(
        id: 'doibantho',
        assetPath: 'assets/icons/doibantho.png',
        title: 'Xem ngày\ndời bàn thờ',
        description: 'Ngày tốt để dời bàn thờ',
      ),
      GoodDayItem(
        id: 'lapbantho',
        assetPath: 'assets/icons/lapbantho.png',
        title: 'Xem ngày\nlập bàn thờ',
        description: 'Ngày tốt để lập bàn thờ',
      ),
      GoodDayItem(
        id: 'thicu',
        assetPath: 'assets/icons/thicu.png',
        title: 'Xem ngày\nthi cử',
        description: 'Ngày tốt để thi cử',
      ),

      // Hàng 3
      GoodDayItem(
        id: 'cungsaogiaihan',
        assetPath: 'assets/icons/cungsaogiaihan.png',
        title: 'Xem ngày\ncúng sao\ngiải hạn',
        description: 'Ngày tốt để cúng sao giải hạn',
      ),
      GoodDayItem(
        id: 'cauanlamphuc',
        assetPath: 'assets/icons/cauanlamphuc.png',
        title: 'Xem ngày\ncầu an -\nlàm phúc',
        description: 'Ngày tốt để cầu an làm phúc',
      ),
      GoodDayItem(
        id: 'nhancongviecmoi',
        assetPath: 'assets/icons/nhancongviecmoi.png',
        title: 'Xem ngày\nnhận công\nviệc mới',
        description: 'Ngày tốt cho nhận công việc mới',
      ),
    ];

    _allGoodDays.assignAll(initialData);
    _applySavedPinnedIds();
    _updatePinnedList();
  }

  /// Cập nhật danh sách được ghim
  void _updatePinnedList() {
    _pinnedGoodDays.assignAll(
      _allGoodDays.where((item) => item.isPinned).toList(),
    );
  }

  /// Toggle pin status cho một item
  void togglePin(String itemId) {
    final index = _allGoodDays.indexWhere((item) => item.id == itemId);
    if (index != -1) {
      final item = _allGoodDays[index];
      if (item.isPinned && pinnedCount <= _minPinned) {
        _showPinLimitMessage('Hãy ghim ít nhất 2 tiện ích xem ngày');
        return;
      }
      if (!item.isPinned && pinnedCount >= _maxPinned) {
        _showPinLimitMessage('Bạn chỉ được ghim 7 tiện ích xem ngày');
        return;
      }
      final updatedItem = item.copyWith(isPinned: !item.isPinned);
      _allGoodDays[index] = updatedItem;
      _updatePinnedList();
    }
  }

  /// Handle khi tap vào một item
  void onItemTap(GoodDayItem item) {
    switch (item.id) {
      case 'tot':
        // Navigate to xem ngay tot xau screen
        Get.toNamed(Routes.XEM_NGAY_TOT_XAU);
        break;
      default:
        // For other items, show coming soon message
        Get.snackbar(
          'Thông báo',
          'Đang phát triển: ${item.title.replaceAll('\n', ' ')}',
          snackPosition: SnackPosition.TOP,
        );
        break;
    }
  }

  /// Handle edit pinned list
  void onEditPinnedList() {
    if (_isEditing.value) {
      _savePinnedSelection();
    }
    _isEditing.value = !_isEditing.value;
  }

  void _applySavedPinnedIds() {
    final savedIds = List<String>.from(StorageService.goodDaysPinnedIds);
    if (savedIds.isEmpty) {
      return;
    }
    if (savedIds.contains('sangcat') && !savedIds.contains('dongtho')) {
      final index = savedIds.indexOf('sangcat');
      if (index != -1) {
        savedIds[index] = 'dongtho';
      }
    }
    for (var i = 0; i < _allGoodDays.length; i++) {
      final item = _allGoodDays[i];
      final shouldPin = savedIds.contains(item.id);
      if (item.isPinned != shouldPin) {
        _allGoodDays[i] = item.copyWith(isPinned: shouldPin);
      }
    }
  }

  void _savePinnedSelection() {
    final pinnedIds = _pinnedGoodDays.map((item) => item.id).toList();
    StorageService.setGoodDaysPinnedIds(pinnedIds);
    if (Get.isRegistered<UtilitiesController>()) {
      Get.find<UtilitiesController>().refreshPinnedGoodDays();
    }
  }

  void _showPinLimitMessage(String message) {
    Get.rawSnackbar(
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: const Color(0xFF1A255B),
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      duration: const Duration(seconds: 2),
      boxShadows: const [
        BoxShadow(
          color: Color(0x40000000),
          offset: Offset(0, 4),
          blurRadius: 14.5,
        ),
      ],
      messageText: Row(
        children: [
          Image.asset(
            'assets/icons/canhbao.png',
            width: 20,
            height: 20,
            fit: BoxFit.contain,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: Colors.white,
                letterSpacing: -0.32,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

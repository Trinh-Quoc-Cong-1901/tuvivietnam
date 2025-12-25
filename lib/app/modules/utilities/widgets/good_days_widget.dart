import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../routes/app_pages.dart';
import '../controllers/utilities_controller.dart';

/// Good Days Widget
/// Widget hiển thị các chức năng xem ngày tốt
class GoodDaysWidget extends StatelessWidget {
  const GoodDaysWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final utilitiesController = Get.find<UtilitiesController>();
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Xem ngày tốt',
            style: TextStyle(
              fontSize: 20.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: 16.h),
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Obx(() {
              final pinnedIds = utilitiesController.pinnedGoodDaysIds;
              final items = _buildPinnedDisplayItems(pinnedIds);
              return Column(
                children: _buildRows(items),
              );
            }),
          ),
        ],
      ),
    );
  }

  List<_GoodDayDisplayItem> _buildPinnedDisplayItems(List<String> pinnedIds) {
    const defaultPinned = [
      'tot',
      'kethon',
      'damngo',
      'dongtho',
      'xuathanh',
      'nhaptrach',
      'muaxe',
    ];
    final resolvedIds = pinnedIds.isEmpty ? defaultPinned : pinnedIds;
    final allItems = <String, _GoodDayDisplayItem>{
      'tot': _GoodDayDisplayItem(
        assetPath: 'assets/icons/tot.png',
        title: 'Xem ngày\ntốt',
        type: 'general',
      ),
      'kethon': _GoodDayDisplayItem(
        assetPath: 'assets/icons/kethon.png',
        title: 'Xem ngày\nkết hôn',
        type: 'wedding',
      ),
      'damngo': _GoodDayDisplayItem(
        assetPath: 'assets/icons/damngo.png',
        title: 'Xem ngày\ndạm ngõ',
        type: 'engagement',
      ),
      'dongtho': _GoodDayDisplayItem(
        assetPath: 'assets/icons/sangcat.png',
        title: 'Xem ngày\nđộng thổ',
        type: 'construction',
      ),
      'sangcat': _GoodDayDisplayItem(
        assetPath: 'assets/icons/sangcat.png',
        title: 'Xem ngày\nsang cát',
        type: 'sang_cat',
      ),
      'xuathanh': _GoodDayDisplayItem(
        assetPath: 'assets/icons/xuathanh.png',
        title: 'Xem ngày\nxuất hành',
        type: 'travel',
      ),
      'nhaptrach': _GoodDayDisplayItem(
        assetPath: 'assets/icons/nhaptrach.png',
        title: 'Xem ngày\nnhập trạch',
        type: 'move_in',
      ),
      'muaxe': _GoodDayDisplayItem(
        assetPath: 'assets/icons/muaxe.png',
        title: 'Xem ngày\nmua xe',
        type: 'buy_car',
      ),
      'muanha': _GoodDayDisplayItem(
        assetPath: 'assets/icons/muanha.png',
        title: 'Xem ngày\nmua nhà',
        type: 'buy_house',
      ),
      'trantrach': _GoodDayDisplayItem(
        assetPath: 'assets/icons/trantrach.png',
        title: 'Xem ngày\ntrấn trạch',
        type: 'tran_trach',
      ),
      'lamgiayto': _GoodDayDisplayItem(
        assetPath: 'assets/icons/lamgiayto.png',
        title: 'Xem ngày\nlàm giấy tờ',
        type: 'paperwork',
      ),
      'khaitruong': _GoodDayDisplayItem(
        assetPath: 'assets/icons/khaitruong.png',
        title: 'Xem ngày\nkhai trương',
        type: 'opening',
      ),
      'kyhopdong': _GoodDayDisplayItem(
        assetPath: 'assets/icons/kyhopdong.png',
        title: 'Xem ngày\nký hợp đồng',
        type: 'contract',
      ),
      'doibantho': _GoodDayDisplayItem(
        assetPath: 'assets/icons/doibantho.png',
        title: 'Xem ngày\ndời bàn thờ',
        type: 'move_altar',
      ),
      'lapbantho': _GoodDayDisplayItem(
        assetPath: 'assets/icons/lapbantho.png',
        title: 'Xem ngày\nlập bàn thờ',
        type: 'setup_altar',
      ),
      'thicu': _GoodDayDisplayItem(
        assetPath: 'assets/icons/thicu.png',
        title: 'Xem ngày\nthi cử',
        type: 'exam',
      ),
      'cungsaogiaihan': _GoodDayDisplayItem(
        assetPath: 'assets/icons/cungsaogiaihan.png',
        title: 'Xem ngày\ncúng sao\ngiải hạn',
        type: 'worship',
      ),
      'cauanlamphuc': _GoodDayDisplayItem(
        assetPath: 'assets/icons/cauanlamphuc.png',
        title: 'Xem ngày\ncầu an -\nlàm phúc',
        type: 'charity',
      ),
      'nhancongviecmoi': _GoodDayDisplayItem(
        assetPath: 'assets/icons/nhancongviecmoi.png',
        title: 'Xem ngày\nnhận công\nviệc mới',
        type: 'new_job',
      ),
    };
    final items = <_GoodDayDisplayItem>[];
    for (final id in resolvedIds) {
      final item = allItems[id];
      if (item != null) {
        items.add(item);
      }
    }
    items.add(
      const _GoodDayDisplayItem(
        assetPath: 'assets/icons/khac.png',
        title: 'Xem ngày\nkhác',
        type: 'other',
      ),
    );
    return items;
  }

  List<Widget> _buildRows(List<_GoodDayDisplayItem> items) {
    final rows = <Widget>[];
    for (var i = 0; i < items.length; i += 4) {
      final rowItems = <Widget>[];
      for (var j = 0; j < 4; j++) {
        final index = i + j;
        if (index < items.length) {
          final item = items[index];
          rowItems.add(
            Expanded(
              child: _buildGoodDayItem(
                assetPath: item.assetPath,
                title: item.title,
                onTap: () => _handleGoodDayTap(item.type),
              ),
            ),
          );
        } else {
          rowItems.add(const Expanded(child: SizedBox()));
        }
        if (j < 3) {
          rowItems.add(SizedBox(width: 12.w));
        }
      }
      rows.add(Row(children: rowItems));
      if (i + 4 < items.length) {
        rows.add(SizedBox(height: 16.h));
      }
    }
    return rows;
  }

  /// Build good day item
  /// Tạo item cho từng chức năng xem ngày tốt
  Widget _buildGoodDayItem({
    required String assetPath,
    required String title,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(0.w),
        child: Column(
          children: [
            Container(
              width: 36.w,
              height: 36.w,
              child: Image.asset(
                assetPath,
                width: 36.w,
                height: 36.w,
                fit: BoxFit.contain,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary,
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Handle good day tap
  /// Xử lý khi tap vào từng chức năng
  void _handleGoodDayTap(String type) {
    switch (type) {
      case 'other':
        // Navigate to good days detail screen
        Get.toNamed(Routes.GOOD_DAYS_DETAIL);
        break;
      case 'general':
        // TODO: Navigate to general good days screen
        _showComingSoonDialog('Xem ngày tốt tổng quát');
        break;
      case 'wedding':
        // TODO: Navigate to wedding good days screen
        _showComingSoonDialog('Xem ngày kết hôn');
        break;
      case 'engagement':
        // TODO: Navigate to engagement good days screen
        _showComingSoonDialog('Xem ngày dạm ngõ');
        break;
      case 'construction':
        // TODO: Navigate to construction good days screen
        _showComingSoonDialog('Xem ngày động thổ');
        break;
      case 'travel':
        // TODO: Navigate to travel good days screen
        _showComingSoonDialog('Xem ngày xuất hành');
        break;
      case 'move_in':
        // TODO: Navigate to move in good days screen
        _showComingSoonDialog('Xem ngày nhập trạch');
        break;
      case 'buy_car':
        // TODO: Navigate to buy car good days screen
        _showComingSoonDialog('Xem ngày mua xe');
        break;
      case 'sang_cat':
        _showComingSoonDialog('Xem ngày sang cát');
        break;
      case 'buy_house':
        _showComingSoonDialog('Xem ngày mua nhà');
        break;
      case 'tran_trach':
        _showComingSoonDialog('Xem ngày trấn trạch');
        break;
      case 'paperwork':
        _showComingSoonDialog('Xem ngày làm giấy tờ');
        break;
      case 'opening':
        _showComingSoonDialog('Xem ngày khai trương');
        break;
      case 'contract':
        _showComingSoonDialog('Xem ngày ký hợp đồng');
        break;
      case 'move_altar':
        _showComingSoonDialog('Xem ngày dời bàn thờ');
        break;
      case 'setup_altar':
        _showComingSoonDialog('Xem ngày lập bàn thờ');
        break;
      case 'exam':
        _showComingSoonDialog('Xem ngày thi cử');
        break;
      case 'worship':
        _showComingSoonDialog('Xem ngày cúng sao giải hạn');
        break;
      case 'charity':
        _showComingSoonDialog('Xem ngày cầu an - làm phúc');
        break;
      case 'new_job':
        _showComingSoonDialog('Xem ngày nhận công việc mới');
        break;
    }
  }

  /// Show coming soon dialog
  void _showComingSoonDialog(String feature) {
    Get.snackbar(
      'Thông báo',
      '$feature đang được phát triển',
      snackPosition: SnackPosition.TOP,
      backgroundColor: Colors.blue.shade50,
      colorText: Colors.blue.shade800,
    );
  }
}

class _GoodDayDisplayItem {
  final String assetPath;
  final String title;
  final String type;

  const _GoodDayDisplayItem({
    required this.assetPath,
    required this.title,
    required this.type,
  });
}

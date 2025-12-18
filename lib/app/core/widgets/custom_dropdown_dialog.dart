import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

/// Custom dropdown dialog widget for page/item selection
class CustomDropdownDialog extends StatefulWidget {
  final List<DropdownItem> items;
  final dynamic currentValue;
  final String title;
  final Function(dynamic value) onItemSelected;
  final double? top;
  final double? left;
  final double? right;
  final double? maxHeight;

  const CustomDropdownDialog({
    super.key,
    required this.items,
    required this.currentValue,
    required this.title,
    required this.onItemSelected,
    this.top,
    this.left,
    this.right,
    this.maxHeight,
  });

  @override
  State<CustomDropdownDialog> createState() => _CustomDropdownDialogState();

  /// Show the dropdown dialog
  static void show({
    required List<DropdownItem> items,
    required dynamic currentValue,
    required String title,
    required Function(dynamic value) onItemSelected,
    double? top,
    double? left,
    double? right,
    double? maxHeight,
  }) {
    Get.dialog(
      Stack(
        children: [
          // Transparent barrier
          Positioned.fill(
            child: GestureDetector(
              onTap: () => Get.back(),
              child: Container(color: Colors.transparent),
            ),
          ),
          // Dialog positioned
          Positioned(
            top: top ?? 500.h,
            left: left ?? 64.w,
            right: right ?? 64.w,
            child: CustomDropdownDialog(
              items: items,
              currentValue: currentValue,
              title: title,
              onItemSelected: onItemSelected,
              maxHeight: maxHeight,
            ),
          ),
        ],
      ),
      barrierDismissible: true,
    );
  }
}

class _CustomDropdownDialogState extends State<CustomDropdownDialog> {
  late ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();

    // Scroll to current item after widget is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToCurrentItem();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToCurrentItem() {
    // Find the index of current item
    final currentIndex = widget.items.indexWhere(
      (item) => item.value == widget.currentValue,
    );

    if (currentIndex != -1 && widget.items.length > 1) {
      // Calculate scroll offset to center the current item
      const itemHeight = 50.0; // Approximate height of each item
      final totalHeight = widget.maxHeight ?? 200.0;
      final visibleItems = (totalHeight / itemHeight).floor();

      // Calculate offset to center current item
      double targetOffset = 0.0;
      if (widget.items.length > visibleItems) {
        final centerIndex = visibleItems ~/ 2;
        final targetIndex = (currentIndex - centerIndex).clamp(0, widget.items.length - visibleItems);
        targetOffset = targetIndex * itemHeight;
      }

      // Ensure we don't scroll beyond bounds
      final maxScrollExtent = (widget.items.length * itemHeight) - totalHeight;
      targetOffset = targetOffset.clamp(0.0, maxScrollExtent.clamp(0.0, double.infinity));

      if (_scrollController.hasClients && targetOffset > 0) {
        _scrollController.animateTo(
          targetOffset,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      borderRadius: BorderRadius.circular(16.r),
      elevation: 8,
      child: Container(
        constraints: BoxConstraints(
          maxHeight: widget.maxHeight ?? 200.h,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: const Color(0xFF6172F3),
            width: 1.w,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header (optional - can be hidden if title is empty)
            if (widget.title.isNotEmpty) ...[
              Padding(
                padding: EdgeInsets.all(20.w),
                child: Text(
                  widget.title,
                  style: TextStyle(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                  ),
                ),
              ),
            ],
            // Scrollable content
            Expanded(
              child: SingleChildScrollView(
                controller: _scrollController,
                child: Column(
                  children: widget.items.map((item) => _buildDropdownItem(item)).toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDropdownItem(DropdownItem item) {
    final isSelected = widget.currentValue == item.value;

    return InkWell(
      onTap: () {
        widget.onItemSelected(item.value);
        Get.back(); // Close dialog
      },
      child: Container(
        width: double.infinity,
        margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 1.h),
        padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 16.w),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFFEEF4FF)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Text(
          item.title,
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.w500,
            color: Color(0xFF1F1F1F),
          ),
        ),
      ),
    );
  }
}

/// Data class for dropdown items
class DropdownItem {
  final String title;
  final dynamic value;

  const DropdownItem({
    required this.title,
    required this.value,
  });
}
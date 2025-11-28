import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../constants/app_colors.dart';

/// Year Dropdown Widget
/// Widget dropdown cho năm xem, có thể tái sử dụng
class YearDropdown extends StatefulWidget {
  final String? selectedYear;
  final Function(String?) onChanged;
  final bool enabled;
  final String? labelText;
  final bool showHeader;
  final bool isFocused;
  final VoidCallback? onTap;

  const YearDropdown({
    super.key,
    this.selectedYear,
    required this.onChanged,
    this.enabled = true,
    this.labelText,
    this.showHeader = true,
    this.isFocused = false,
    this.onTap,
  });

  @override
  State<YearDropdown> createState() => _YearDropdownState();
}

class _YearDropdownState extends State<YearDropdown> {
  bool isOpen = false;
  OverlayEntry? overlayEntry;
  final LayerLink layerLink = LayerLink();
  final GlobalKey dropdownKey = GlobalKey();

  // Generate years from current year to 2100
  late List<String> years;

  @override
  void initState() {
    super.initState();
    final currentYear = DateTime.now().year;
    years = List.generate(2100 - currentYear + 1, (index) => (currentYear + index).toString());
  }

  @override
  void dispose() {
    // Đảm bảo overlay được dọn dẹp trước khi dispose
    if (overlayEntry != null) {
      overlayEntry?.remove();
      overlayEntry = null;
    }
    super.dispose();
  }

  void openDropdown() {
    if (isOpen || !widget.enabled || !mounted) return;

    final context = dropdownKey.currentContext;
    if (context == null) return;

    final RenderBox renderBox = context.findRenderObject() as RenderBox;
    final size = renderBox.size;

    overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        width: 120.w, // Giới hạn width của overlay
        child: CompositedTransformFollower(
          link: layerLink,
          showWhenUnlinked: false,
          offset: Offset(0, size.height + 8.h),
          child: Material(
            color: Colors.transparent,
            child: _buildDropdownList(),
          ),
        ),
      ),
    );

    if (mounted && overlayEntry != null) {
      Overlay.of(context).insert(overlayEntry!);
      setState(() {
        isOpen = true;
      });
    }
  }

  void closeDropdown() {
    if (!isOpen) return;

    overlayEntry?.remove();
    overlayEntry = null;
    if (mounted) {
      setState(() {
        isOpen = false;
      });
    }
  }

  Widget _buildDropdownList() {
    return Container(
      width: 120.w, // Chiều rộng cố định vừa đủ
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: Color(0xFF6172F3),
          width: 1.w,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          if (widget.showHeader) _buildDropdownHeader(),

          // List items
          Container(
            constraints: BoxConstraints(
              maxHeight: 300.h,
            ),
            child: ListView.separated(
              padding: EdgeInsets.all(8.w),
              shrinkWrap: true,
              itemCount: years.length,
              separatorBuilder: (context, index) => SizedBox(height: 4.h),
              itemBuilder: (context, index) {
                final year = years[index];
                final isSelected = widget.selectedYear == year;

                return _buildDropdownItem(year, isSelected);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdownHeader() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(12.r),
          topRight: Radius.circular(12.r),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.diamond,
            color: Colors.white,
            size: 16.sp,
          ),
          SizedBox(width: 8.w),
          Text(
            'Dropdown năm xem',
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdownItem(String year, bool isSelected) {
    return GestureDetector(
      onTap: () {
        widget.onChanged(year);
        closeDropdown();
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: isSelected ? Color(0xFFEEF4FF) : Colors.transparent,
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Text(
          year,
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            color: AppColors.textPrimary,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.enabled ? () {
        widget.onTap?.call(); // Gọi callback để set focus
        if (isOpen) {
          closeDropdown();
        } else {
          openDropdown();
        }
      } : null,
      child: CompositedTransformTarget(
        link: layerLink,
        child: Container(
          key: dropdownKey,
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(
              color: widget.enabled && (isOpen || widget.isFocused) ? AppColors.primary : Color(0xFFD9D9D9),
              width: 1.w,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  widget.selectedYear ?? 'Chọn năm xem',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w400,
                    color: widget.selectedYear != null
                      ? AppColors.textPrimary
                      : Color(0xFFBBBBBB),
                  ),
                ),
              ),
              AnimatedRotation(
                turns: isOpen ? 0.5 : 0,
                duration: Duration(milliseconds: 200),
                child: Icon(
                  Icons.keyboard_arrow_down,
                  color: AppColors.textPrimary,
                  size: 20.sp,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
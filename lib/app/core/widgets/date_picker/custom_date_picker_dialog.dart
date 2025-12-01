import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../utils/lunar_service.dart' as lunar;

/// Custom date picker dialog for la so tu vi with lunar/solar support
class CustomDatePickerDialog extends StatefulWidget {
  final DateTime? initialDate;
  final bool initialIsLunar;
  final Function(DateTime, bool) onDateSelected; // (date, isLunar)

  const CustomDatePickerDialog({
    super.key,
    this.initialDate,
    this.initialIsLunar = false,
    required this.onDateSelected,
  });

  @override
  State<CustomDatePickerDialog> createState() => _CustomDatePickerDialogState();
}

class _CustomDatePickerDialogState extends State<CustomDatePickerDialog> {
  late DateTime selectedDate;
  late bool isLunar;
  late FixedExtentScrollController dayController;
  late FixedExtentScrollController monthController;
  late FixedExtentScrollController yearController;

  final int currentYear = DateTime.now().year;
  final int minYear = 1900;
  late DateTime maxAllowedDate; // Maximum date user can select

  List<int> days = [];
  final List<int> months = List.generate(12, (index) => index + 1);
  final List<String> monthNames = [
    'Tháng 1',
    'Tháng 2',
    'Tháng 3',
    'Tháng 4',
    'Tháng 5',
    'Tháng 6',
    'Tháng 7',
    'Tháng 8',
    'Tháng 9',
    'Tháng 10',
    'Tháng 11',
    'Tháng 12'
  ];
  late List<int> years;

  @override
  void initState() {
    super.initState();
    selectedDate = widget.initialDate ?? DateTime(2000, 1, 1);
    isLunar = widget.initialIsLunar;

    // Normalize selectedDate based on calendar mode
    if (isLunar) {
      selectedDate = _convertSolarToLunarDate(selectedDate);
    }

    // Calculate max allowed date based on calendar type
    _updateMaxAllowedDate();

    // Generate years from minYear up to current year (oldest to newest)
    years = List.generate(
        currentYear - minYear + 1, (index) => minYear + index);

    _updateDaysInMonth();

    // Set initial scroll positions (with bounds checking)
    final validMonths = _getValidMonths();
    final initialDayIndex = (selectedDate.day - 1).clamp(0, days.length - 1);
    final initialMonthIndex = validMonths.indexOf(selectedDate.month).clamp(0, validMonths.length - 1);
    final initialYearIndex = years.indexOf(selectedDate.year).clamp(0, years.length - 1);

    dayController = FixedExtentScrollController(initialItem: initialDayIndex);
    monthController = FixedExtentScrollController(initialItem: initialMonthIndex);
    yearController = FixedExtentScrollController(initialItem: initialYearIndex);
  }

  /// Update maximum allowed date based on calendar type
  void _updateMaxAllowedDate() {
    final today = DateTime.now();
    if (isLunar) {
      // For lunar mode: limit to today's lunar date
      final lunarToday = lunar.LunarService.getSolarToLunar(today);
      maxAllowedDate = DateTime(lunarToday.year, lunarToday.month, lunarToday.day);
    } else {
      // For solar mode: today
      maxAllowedDate = today;
    }
  }

  /// Check if a date is valid (not exceeding max allowed)
  bool _isDateValid(DateTime date) {
    if (isLunar) {
      // For lunar: compare year, then month, then day
      if (date.year > maxAllowedDate.year) return false;
      if (date.year < maxAllowedDate.year) return true;
      // Same year: compare month
      if (date.month > maxAllowedDate.month) return false;
      if (date.month < maxAllowedDate.month) return true;
      // Same year and month: compare day
      return date.day <= maxAllowedDate.day;
    } else {
      // For solar: direct comparison
      return date.isBefore(maxAllowedDate) ||
             date.isAtSameMomentAs(maxAllowedDate) ||
             (date.year == maxAllowedDate.year &&
              date.month == maxAllowedDate.month &&
              date.day == maxAllowedDate.day);
    }
  }

  void _updateDaysInMonth() {
    int daysInMonth;

    if (isLunar) {
      daysInMonth = _getDaysInLunarMonth(selectedDate.year, selectedDate.month);
    } else {
      daysInMonth = DateTime(selectedDate.year, selectedDate.month + 1, 0).day;
    }

    final limitToMax = selectedDate.year == maxAllowedDate.year &&
        selectedDate.month == maxAllowedDate.month;

    final maxDay = limitToMax ? maxAllowedDate.day.clamp(1, daysInMonth) : daysInMonth;
    days = List.generate(maxDay, (index) => index + 1);
  }

  /// Get valid months for current selected year
  List<int> _getValidMonths() {
    if (selectedDate.year == maxAllowedDate.year) {
      // Current year: only show months up to maxAllowedDate.month
      return List.generate(maxAllowedDate.month, (index) => index + 1);
    }

    // Past years: show all 12 months
    return List.generate(12, (index) => index + 1);
  }

  /// Get valid month names for current selected year
  List<String> _getValidMonthNames() {
    final validMonths = _getValidMonths();
    return validMonths.map((m) => monthNames[m - 1]).toList();
  }

  void _onDateChanged() {
    setState(() {
      _updateDaysInMonth();
      // Adjust day if it exceeds the new month's limit
      if (selectedDate.day > days.length) {
        selectedDate =
            DateTime(selectedDate.year, selectedDate.month, days.length);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (dayController.hasClients) {
            dayController.animateToItem(
              days.length - 1,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
            );
          }
        });
      }
    });
  }

  @override
  void dispose() {
    dayController.dispose();
    monthController.dispose();
    yearController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Dialogs are laid out with loose (potentially unbounded) height constraints.
    // Bounding the height keeps the internal flex widgets (Expanded in columns/rows)
    // from throwing layout assertions.
    final maxDialogHeight = MediaQuery.of(context).size.height * 0.8;

    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: 340.w,
          maxHeight: maxDialogHeight,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20.r),
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 20,
                  spreadRadius: 0,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildHeader(),
                _buildDatePickers(),
                _buildActions(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(24.w, 20.h, 24.w, 16.h),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Color(0xFFE0E0E0),
            width: 1,
          ),
        ),
      ),
      child: Column(
        children: [
          Text(
            'Chọn ngày sinh',
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          SizedBox(height: 16.h),
          // Calendar type toggle
          Container(
            width: 230.w,
            height: 44.h,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22.r),
              border: Border.all(
                color: const Color(0xFFD9D9D9),
                width: 1,
              ),
            ),
            padding: EdgeInsets.all(4.w),
            child: Row(
              children: [
                Expanded(
                  child: _buildCalendarTypeButton('Dương lịch', !isLunar),
                ),
                SizedBox(width: 4.w),
                Expanded(
                  child: _buildCalendarTypeButton('Âm lịch', isLunar),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalendarTypeButton(String label, bool selected) {
    return GestureDetector(
      onTap: () {
        setState(() {
          final newIsLunar = label == 'Âm lịch';
          if (isLunar != newIsLunar) {
            isLunar = newIsLunar;

            // Convert currently selected date to the target calendar before clamping
            selectedDate = isLunar
                ? _convertSolarToLunarDate(selectedDate)
                : _convertLunarToSolarDate(selectedDate);

            _updateMaxAllowedDate();

            // Adjust selectedDate to be within valid range
            final validMonths = _getValidMonths();

            // Adjust year if needed
            if (selectedDate.year > maxAllowedDate.year) {
              selectedDate = DateTime(maxAllowedDate.year, maxAllowedDate.month, maxAllowedDate.day);
            }

            // Adjust month if needed
            if (selectedDate.year == maxAllowedDate.year && !validMonths.contains(selectedDate.month)) {
              selectedDate = DateTime(selectedDate.year, validMonths.last, selectedDate.day);
            }

            // Update days list based on adjusted year/month
            _updateDaysInMonth();

            // Adjust day if needed
            if (selectedDate.day > days.length) {
              selectedDate = DateTime(selectedDate.year, selectedDate.month, days.length);
            }

            // Update scroll positions
            WidgetsBinding.instance.addPostFrameCallback((_) {
              // Update day scroll position
              if (dayController.hasClients) {
                final dayIndex = (selectedDate.day - 1).clamp(0, days.length - 1);
                dayController.jumpToItem(dayIndex);
              }

              // Update month scroll position
              if (monthController.hasClients) {
                final monthIndex = validMonths.indexOf(selectedDate.month).clamp(0, validMonths.length - 1);
                monthController.jumpToItem(monthIndex);
              }

              // Update year scroll position
              if (yearController.hasClients) {
                final yearIndex = years.indexOf(selectedDate.year).clamp(0, years.length - 1);
                yearController.jumpToItem(yearIndex);
              }
            });
          }
        });
      },
      child: Container(
        height: double.infinity,
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFEAF0FF) : Colors.transparent,
          borderRadius: BorderRadius.circular(18.r),
        ),
        alignment: Alignment.center,
        child: AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 150),
          style: TextStyle(
            fontSize: 15.sp,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? const Color(0xFF3F51B5) : const Color(0xFF4A4A4A),
          ),
          child: Text(label),
        ),
      ),
    );
  }

  Widget _buildDatePickers() {
    return Container(
      height: 240.h,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
      child: Row(
        children: [
          // Day picker
          Expanded(
            flex: 2,
            child: _buildWheelPicker(
              controller: dayController,
              items: days,
              onSelectedItemChanged: (index) {
                selectedDate = DateTime(
                    selectedDate.year, selectedDate.month, days[index]);
              },
              label: 'Ngày',
            ),
          ),

          SizedBox(width: 8.w),

          // Month picker
          Expanded(
            flex: 3,
            child: _buildMonthWheelPicker(
              controller: monthController,
              items: _getValidMonthNames(),
              onSelectedItemChanged: (index) {
                final validMonths = _getValidMonths();
                final newDate = DateTime(
                    selectedDate.year, validMonths[index], selectedDate.day);
                selectedDate = newDate;
                _onDateChanged();
              },
              label: 'Tháng',
            ),
          ),

          SizedBox(width: 8.w),

          // Year picker
          Expanded(
            flex: 2,
            child: _buildWheelPicker(
              controller: yearController,
              items: years,
              onSelectedItemChanged: (index) {
                final newYear = years[index];
                final oldMonth = selectedDate.month;

                // Check if current month is valid for new year
                final validMonths = (newYear == maxAllowedDate.year)
                    ? List.generate(maxAllowedDate.month, (i) => i + 1)
                    : List.generate(12, (i) => i + 1);

                // Adjust month if needed
                final adjustedMonth = validMonths.contains(oldMonth)
                    ? oldMonth
                    : validMonths.last;

                selectedDate = DateTime(newYear, adjustedMonth, selectedDate.day);
                _onDateChanged();

                // Always rebuild month picker when year changes (because valid months change)
                // and update scroll position if month was adjusted
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (monthController.hasClients) {
                    final monthIndex = validMonths.indexOf(adjustedMonth).clamp(0, validMonths.length - 1);
                    monthController.jumpToItem(monthIndex);
                  }
                });
              },
              label: 'Năm',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWheelPicker({
    required FixedExtentScrollController controller,
    required List<int> items,
    required Function(int) onSelectedItemChanged,
    required String label,
  }) {
    return Column(
      children: [
        // Label
        Text(
          label,
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.w500,
            color: Color(0xFF434343),
          ),
        ),

        SizedBox(height: 8.h),

        // Wheel picker with built-in selection background
        Expanded(
          child: Stack(
            children: [
              // Selection highlight - perfectly centered
              Positioned.fill(
                child: Center(
                  child: Container(
                    height: 44.h,
                    margin: EdgeInsets.symmetric(horizontal: 4.w),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F8FF),
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(
                        color: const Color(0xFF6172F3),
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
              ),

              // Wheel picker
              ListWheelScrollView.useDelegate(
                controller: controller,
                itemExtent: 44.h,
                physics: const FixedExtentScrollPhysics(),
                diameterRatio: 2.5,
                perspective: 0.003,
                squeeze: 0.9,
                onSelectedItemChanged: onSelectedItemChanged,
                childDelegate: ListWheelChildBuilderDelegate(
                  builder: (context, index) {
                    if (index < 0 || index >= items.length) return null;

                    return Container(
                      height: 44.h,
                      alignment: Alignment.center,
                      child: AnimatedBuilder(
                        animation: controller,
                        builder: (context, child) {
                          double itemOffset = 0;
                          if (controller.hasClients) {
                            final position = controller.position;
                            if (position.hasContentDimensions) {
                              itemOffset = (position.pixels / 44.h) - index;
                            }
                          }

                          final isSelected = itemOffset.abs() < 0.5;
                          final opacity =
                              (1 - (itemOffset.abs().clamp(0.0, 1.0) * 0.5));

                          return Container(
                            width: double.infinity,
                            alignment: Alignment.center,
                            child: Opacity(
                              opacity: opacity,
                              child: Text(
                                items[index].toString(),
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: isSelected ? 18.sp : 15.sp,
                                  fontWeight: isSelected
                                      ? FontWeight.w600
                                      : FontWeight.w500,
                                  color: Color(0xFF141414),
                                  height: 1.2,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                  childCount: items.length,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMonthWheelPicker({
    required FixedExtentScrollController controller,
    required List<String> items,
    required Function(int) onSelectedItemChanged,
    required String label,
  }) {
    return Column(
      children: [
        // Label
        Text(
          label,
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.w500,
            color: Color(0xFF434343),
          ),
        ),

        SizedBox(height: 8.h),

        // Wheel picker with built-in selection background
        Expanded(
          child: Stack(
            children: [
              // Selection highlight - perfectly centered
              Positioned.fill(
                child: Center(
                  child: Container(
                    height: 44.h,
                    margin: EdgeInsets.symmetric(horizontal: 4.w),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F8FF),
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(
                        color: const Color(0xFF6172F3),
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
              ),

              // Wheel picker
              ListWheelScrollView.useDelegate(
                controller: controller,
                itemExtent: 44.h,
                physics: const FixedExtentScrollPhysics(),
                diameterRatio: 2.5,
                perspective: 0.003,
                squeeze: 0.9,
                onSelectedItemChanged: onSelectedItemChanged,
                childDelegate: ListWheelChildBuilderDelegate(
                  builder: (context, index) {
                    if (index < 0 || index >= items.length) return null;

                    return Container(
                      height: 44.h,
                      alignment: Alignment.center,
                      child: AnimatedBuilder(
                        animation: controller,
                        builder: (context, child) {
                          double itemOffset = 0;
                          if (controller.hasClients) {
                            final position = controller.position;
                            if (position.hasContentDimensions) {
                              itemOffset = (position.pixels / 44.h) - index;
                            }
                          }

                          final isSelected = itemOffset.abs() < 0.5;
                          final opacity =
                              (1 - (itemOffset.abs().clamp(0.0, 1.0) * 0.5));

                          return Container(
                            width: double.infinity,
                            alignment: Alignment.center,
                            child: Opacity(
                              opacity: opacity,
                              child: Text(
                                items[index],
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: isSelected ? 16.sp : 13.sp,
                                  fontWeight: isSelected
                                      ? FontWeight.w600
                                      : FontWeight.w500,
                                  color: Color(0xFF141414),
                                  height: 1.2,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                  childCount: items.length,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActions() {
    return Container(
      padding: EdgeInsets.fromLTRB(24.w, 12.h, 24.w, 24.h),
      child: Row(
        children: [
          // Cancel button
          Expanded(
            child: Container(
              height: 40.h,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(
                  color: Color(0xFF6172F3),
                  width: 1.w,
                ),
                color: Colors.white,
              ),
              child: ElevatedButton(
                onPressed: () => Get.back(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  shadowColor: Colors.transparent,
                  elevation: 0,
                  padding: EdgeInsets.symmetric(vertical: 8.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                child: Text(
                  'Hủy',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF6172F3),
                  ),
                ),
              ),
            ),
          ),

          SizedBox(width: 16.w),

          // Confirm button
          Expanded(
            child: Container(
              height: 40.h,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12.r),
                color: Color(0xFF6172F3),
              ),
              child: ElevatedButton(
                onPressed: () {
                  final resultDate = isLunar
                      ? _convertLunarToSolarDate(selectedDate)
                      : selectedDate;
                  widget.onDateSelected(resultDate, isLunar);
                  Get.back();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF6172F3),
                  shadowColor: Colors.transparent,
                  elevation: 0,
                  padding: EdgeInsets.symmetric(vertical: 8.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                child: Text(
                  'Chọn',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Convert a solar date to a DateTime carrying lunar values
  DateTime _convertSolarToLunarDate(DateTime solarDate) {
    final lunarDate = lunar.LunarService.getSolarToLunar(solarDate);
    return DateTime(lunarDate.year, lunarDate.month, lunarDate.day);
  }

  /// Convert a DateTime carrying lunar values to solar DateTime
  DateTime _convertLunarToSolarDate(DateTime lunarDate) {
    try {
      return lunar.LunarService.getLunarToSolar(
        lunarDate.day,
        lunarDate.month,
        lunarDate.year,
        false,
      );
    } catch (_) {
      return lunarDate; // Fallback: return as-is to avoid crash
    }
  }

  /// Determine number of days in a lunar month by probing conversions
  int _getDaysInLunarMonth(int year, int month) {
    for (int day = 30; day >= 28; day--) {
      try {
        lunar.LunarService.getLunarToSolar(day, month, year, false);
        return day;
      } catch (_) {
        continue;
      }
    }
    return 29; // sensible default
  }

  Widget _buildActionButton({
    required String text,
    required VoidCallback onPressed,
    required bool isPrimary,
  }) {
    return Container(
      height: 44.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22.r),
        gradient: isPrimary
            ? const LinearGradient(
                begin: Alignment.centerRight,
                end: Alignment.centerLeft,
                colors: [
                  Color(0xFF6290EE),
                  Color(0xFF78B9F7),
                ],
              )
            : null,
        color: isPrimary ? null : Colors.transparent,
        border: isPrimary
            ? null
            : Border.all(
                color: Colors.grey.withValues(alpha: 0.3),
                width: 1,
              ),
      ),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22.r),
          ),
          padding: EdgeInsets.zero,
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.w600,
            color: isPrimary ? Colors.white : Colors.black87,
          ),
        ),
      ),
    );
  }
}

/// Extension to show the custom date picker
extension CustomDatePickerExtension on BuildContext {
  Future<({DateTime? date, bool isLunar})?> showCustomDatePicker({
    DateTime? initialDate,
    bool initialIsLunar = false,
  }) async {
    DateTime? selectedDate;
    bool selectedIsLunar = initialIsLunar;

    await showDialog<void>(
      context: this,
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder: (context) => CustomDatePickerDialog(
        initialDate: initialDate,
        initialIsLunar: initialIsLunar,
        onDateSelected: (date, isLunar) {
          selectedDate = date;
          selectedIsLunar = isLunar;
        },
      ),
    );

    if (selectedDate != null) {
      return (date: selectedDate, isLunar: selectedIsLunar);
    }
    return null;
  }
}

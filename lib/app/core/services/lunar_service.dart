/// Lunar calendar conversion service
/// Service để chuyển đổi giữa dương lịch và âm lịch
class LunarService {
  /// Convert solar date to lunar date
  /// Chuyển đổi từ dương lịch sang âm lịch
  static LunarDateTime getSolarToLunar(DateTime solarDate) {
    // Simplified lunar calendar conversion
    // This is a basic implementation - for production, use a proper lunar calendar library

    // For demo purposes, we'll use a simplified calculation
    // Real implementation would require complex astronomical calculations
    int lunarYear = solarDate.year;
    int lunarMonth = solarDate.month;
    int lunarDay = solarDate.day;

    // Simple offset for demo (this is not accurate!)
    // In reality, lunar calendar conversion is very complex
    if (solarDate.day > 15) {
      lunarDay = solarDate.day - 15;
      lunarMonth = solarDate.month == 12 ? 1 : solarDate.month + 1;
      if (lunarMonth == 1) {
        lunarYear = solarDate.year + 1;
      }
    } else {
      lunarDay = solarDate.day;
      lunarMonth = solarDate.month;
    }

    return LunarDateTime(
      year: lunarYear,
      month: lunarMonth,
      day: lunarDay,
    );
  }

  /// Convert lunar date to solar date
  /// Chuyển đổi từ âm lịch sang dương lịch
  static DateTime getLunarToSolar(int lunarYear, int lunarMonth, int lunarDay) {
    // Simplified conversion back to solar
    // This is also a basic implementation

    DateTime solarDate;
    if (lunarDay > 15) {
      solarDate = DateTime(lunarYear, lunarMonth, lunarDay);
    } else {
      if (lunarMonth == 1) {
        solarDate = DateTime(lunarYear - 1, 12, lunarDay + 15);
      } else {
        solarDate = DateTime(lunarYear, lunarMonth - 1, lunarDay + 15);
      }
    }

    return solarDate;
  }

  /// Check if a lunar year is a leap year
  /// Kiểm tra năm âm lịch có phải năm nhuận không
  static bool isLunarLeapYear(int year) {
    // Simplified leap year calculation for lunar calendar
    // Real lunar leap years have different rules
    return year % 19 == 0 || year % 19 == 3 || year % 19 == 6 ||
           year % 19 == 9 || year % 19 == 11 || year % 19 == 14 ||
           year % 19 == 17;
  }

  /// Get days in lunar month
  /// Lấy số ngày trong tháng âm lịch
  static int getDaysInLunarMonth(int year, int month) {
    // Lunar months alternate between 29 and 30 days
    // This is a simplified implementation
    if (month == 2 && isLunarLeapYear(year)) {
      return 30;
    }

    // Most lunar months have 29 or 30 days
    return (month % 2 == 0) ? 29 : 30;
  }
}

/// Lunar date time model
/// Model cho ngày tháng âm lịch
class LunarDateTime {
  final int year;
  final int month;
  final int day;

  const LunarDateTime({
    required this.year,
    required this.month,
    required this.day,
  });

  @override
  String toString() {
    return 'LunarDateTime(year: $year, month: $month, day: $day)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is LunarDateTime &&
        other.year == year &&
        other.month == month &&
        other.day == day;
  }

  @override
  int get hashCode => Object.hash(year, month, day);
}
import 'lunar_service.dart';

/// Wrapper class for LunarService to maintain compatibility
/// This is an alias to LunarService for tuvivietnam
class LunarUtils {
  /// Converts a lunar date to solar (Gregorian) date
  static DateTime convertLunarToSolar(
    DateTime lunarDate,
  ) {
    try {
      return LunarService.getLunarToSolar(
        lunarDate.day,
        lunarDate.month,
        lunarDate.year,
        false,
      );
    } catch (e) {
      throw Exception('Failed to convert lunar date to solar date: $e');
    }
  }

  /// Converts a solar (Gregorian) date to lunar date
  /// Returns LunarDate object instead of DateTime to avoid confusion
  static LunarDate convertSolarToLunar(
    DateTime solarDate,
  ) {
    try {
      return LunarService.getSolarToLunar(solarDate);
    } catch (e) {
      throw Exception('Failed to convert solar date to lunar date: $e');
    }
  }

  /// Converts a solar (Gregorian) date to lunar date and returns as DateTime
  /// ⚠️ WARNING: The returned DateTime contains lunar calendar values but uses Gregorian structure
  /// Use this only when you need DateTime object for compatibility reasons
  @Deprecated('Use convertSolarToLunar() instead - returns proper LunarDate object')
  static DateTime convertSolarToLunarAsDateTime(
    DateTime solarDate,
  ) {
    try {
      final lunarDate = LunarService.getSolarToLunar(solarDate);
      return DateTime(lunarDate.year, lunarDate.month, lunarDate.day);
    } catch (e) {
      throw Exception('Failed to convert solar date to lunar date: $e');
    }
  }

  /// Gets the first and last day of a lunar month in solar calendar
  static Future<Map<String, DateTime>> getFirstAndLastDayOfLunarMonth(
    int month,
    int year,
  ) async {
    try {
      final firstLunarDay = DateTime(year, month, 1);
      final firstSolarDay = convertLunarToSolar(firstLunarDay);

      DateTime? lastSolarDay;

      // Find the actual last day of lunar month by checking from 30 down to 28
      for (int day = 30; day >= 28; day--) {
        try {
          final testLunarDay = DateTime(year, month, day);
          final testSolarDay = convertLunarToSolar(testLunarDay);

          // If successful conversion, this is a valid day
          lastSolarDay = testSolarDay;
          break;
        } catch (e) {
          // Continue to next lower day
          continue;
        }
      }

      // If no valid day found, default to 29th day
      lastSolarDay ??= convertLunarToSolar(DateTime(year, month, 29));

      return {
        'first': firstSolarDay,
        'last': lastSolarDay,
      };
    } catch (e) {
      throw Exception('Error calculating lunar month range: $e');
    }
  }
}
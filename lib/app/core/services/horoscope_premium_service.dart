import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Service quản lý trạng thái premium của từng lá số riêng lẻ
class HoroscopePremiumService extends GetxService {
  static HoroscopePremiumService get instance => Get.find<HoroscopePremiumService>();

  static const String _keyPrefix = 'horoscope_premium_';
  late SharedPreferences _prefs;

  @override
  Future<void> onInit() async {
    super.onInit();
    _prefs = await SharedPreferences.getInstance();
  }

  /// Lấy key cho một lá số cụ thể
  String _getKeyForSheet(String sheetName) {
    return '$_keyPrefix$sheetName';
  }

  /// Kiểm tra xem lá số có đã được unlock premium chưa
  bool isSheetPremiumUnlocked(String sheetName) {
    if (sheetName.isEmpty) return false;
    final key = _getKeyForSheet(sheetName);
    return _prefs.getBool(key) ?? false;
  }

  /// Đánh dấu lá số là đã unlock premium
  Future<bool> markSheetAsPremium(String sheetName) async {
    if (sheetName.isEmpty) return false;

    try {
      final key = _getKeyForSheet(sheetName);
      final success = await _prefs.setBool(key, true);

      if (success) {
        print('✅ Sheet "$sheetName" marked as premium');
      } else {
        print('❌ Failed to mark sheet "$sheetName" as premium');
      }

      return success;
    } catch (e) {
      print('❌ Error marking sheet as premium: $e');
      return false;
    }
  }

  /// Xóa trạng thái premium của một lá số (dùng để test hoặc reset)
  Future<bool> removeSheetPremium(String sheetName) async {
    if (sheetName.isEmpty) return false;

    try {
      final key = _getKeyForSheet(sheetName);
      final success = await _prefs.remove(key);

      if (success) {
        print('✅ Premium status removed for sheet "$sheetName"');
      }

      return success;
    } catch (e) {
      print('❌ Error removing sheet premium status: $e');
      return false;
    }
  }

  /// Lấy danh sách tất cả lá số đã unlock premium
  List<String> getAllPremiumSheets() {
    try {
      final allKeys = _prefs.getKeys();
      final premiumSheets = <String>[];

      for (final key in allKeys) {
        if (key.startsWith(_keyPrefix) && (_prefs.getBool(key) ?? false)) {
          // Loại bỏ prefix để lấy tên lá số
          final sheetName = key.substring(_keyPrefix.length);
          premiumSheets.add(sheetName);
        }
      }

      return premiumSheets;
    } catch (e) {
      print('❌ Error getting all premium sheets: $e');
      return [];
    }
  }

  /// Xóa tất cả trạng thái premium (dùng để reset)
  Future<bool> clearAllPremiumStatus() async {
    try {
      final allKeys = _prefs.getKeys();
      final premiumKeys = allKeys.where((key) => key.startsWith(_keyPrefix));

      for (final key in premiumKeys) {
        await _prefs.remove(key);
      }

      print('✅ All premium status cleared');
      return true;
    } catch (e) {
      print('❌ Error clearing all premium status: $e');
      return false;
    }
  }

  /// Debug: In ra tất cả lá số premium
  void debugPrintAllPremiumSheets() {
    final premiumSheets = getAllPremiumSheets();
    print('🔍 Premium sheets: $premiumSheets');
  }
}
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Service quản lý trạng thái premium cho tương hợp
class CompatibilityPremiumService extends GetxService {
  static CompatibilityPremiumService get instance =>
      Get.find<CompatibilityPremiumService>();

  static const String _keyPrefix = 'compatibility_premium_';
  late SharedPreferences _prefs;

  @override
  Future<void> onInit() async {
    super.onInit();
    _prefs = await SharedPreferences.getInstance();
  }

  String _getKeyForCompatibility(String key) {
    return '$_keyPrefix$key';
  }

  bool isCompatibilityPremiumUnlocked(String key) {
    if (key.isEmpty) return false;
    final storageKey = _getKeyForCompatibility(key);
    return _prefs.getBool(storageKey) ?? false;
  }

  Future<bool> markCompatibilityAsPremium(String key) async {
    if (key.isEmpty) return false;
    try {
      final storageKey = _getKeyForCompatibility(key);
      return await _prefs.setBool(storageKey, true);
    } catch (e) {
      return false;
    }
  }
}

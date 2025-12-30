import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static late SharedPreferences _preferences;

  // Storage keys
  static const String _keyIsFirstTime = 'is_first_time';
  static const String _keyOnboardingCompleted = 'onboarding_completed';
  static const String _keyIsLoggedIn = 'is_logged_in';
  static const String _keyUserToken = 'user_token';
  static const String _keyRefreshToken = 'refresh_token';
  static const String _keyFirstTimeLogin = 'first_time_login';
  static const String _keyHoroscopeSheetsCount = 'horoscope_sheets_count';
  static const String _keyPremiumLifetime = 'premium_lifetime';
  static const String _keyGoodDaysPinnedIds = 'good_days_pinned_ids';

  /// Initialize SharedPreferences
  static Future<void> init() async {
    _preferences = await SharedPreferences.getInstance();
  }

  /// Check if this is the first time user opens the app
  static bool get isFirstTime {
    return _preferences.getBool(_keyIsFirstTime) ?? true;
  }

  /// Mark that user has opened the app
  static Future<void> markAppOpened() async {
    await _preferences.setBool(_keyIsFirstTime, false);
  }

  /// Check if onboarding has been completed
  static bool get isOnboardingCompleted {
    return _preferences.getBool(_keyOnboardingCompleted) ?? false;
  }

  /// Mark onboarding as completed
  static Future<void> markOnboardingCompleted() async {
    await _preferences.setBool(_keyOnboardingCompleted, true);
  }

  /// Check if user is logged in
  static bool get isLoggedIn {
    return _preferences.getBool(_keyIsLoggedIn) ?? false;
  }

  /// Get stored user token
  static String? get userToken {
    return _preferences.getString(_keyUserToken);
  }

  /// Get stored refresh token
  static String? get refreshToken {
    return _preferences.getString(_keyRefreshToken);
  }

  /// Get refresh token (async method for compatibility)
  static Future<String?> getRefreshToken() async {
    return _preferences.getString(_keyRefreshToken);
  }

  /// Check if this is the first time user logs in after onboarding
  static bool get isFirstTimeLogin {
    return _preferences.getBool(_keyFirstTimeLogin) ?? true;
  }

  /// Mark that user has completed first login
  static Future<void> markFirstLoginCompleted() async {
    await _preferences.setBool(_keyFirstTimeLogin, false);
  }

  /// Save login status and token
  static Future<void> saveLoginData(String token) async {
    await _preferences.setBool(_keyIsLoggedIn, true);
    await _preferences.setString(_keyUserToken, token);
  }

  /// Save refresh token
  static Future<void> saveRefreshToken(String refreshToken) async {
    await _preferences.setString(_keyRefreshToken, refreshToken);
  }

  /// Logout user
  static Future<void> logout() async {
    await _preferences.setBool(_keyIsLoggedIn, false);
    await _preferences.remove(_keyUserToken);
    await _preferences.remove(_keyRefreshToken);
  }

  /// Reset all onboarding related flags (for testing)
  static Future<void> resetOnboarding() async {
    await _preferences.setBool(_keyIsFirstTime, true);
    await _preferences.setBool(_keyOnboardingCompleted, false);
    await _preferences.setBool(_keyFirstTimeLogin, true);
  }

  /// Clear all app data (for testing)
  static Future<void> clearAllData() async {
    await _preferences.clear();
  }

  /// Get current horoscope sheets count (default: 0)
  static int get horoscopeSheetsCount {
    return _preferences.getInt(_keyHoroscopeSheetsCount) ?? 0;
  }

  /// Set horoscope sheets count
  static Future<void> setHoroscopeSheetsCount(int count) async {
    await _preferences.setInt(_keyHoroscopeSheetsCount, count);
  }

  /// Add horoscope sheets to current count
  static Future<void> addHoroscopeSheets(int count) async {
    final currentCount = horoscopeSheetsCount;
    final newCount = currentCount + count;
    await setHoroscopeSheetsCount(newCount);
  }

  /// Check if user has premium lifetime access
  static bool get hasPremiumLifetime {
    return _preferences.getBool(_keyPremiumLifetime) ?? false;
  }

  /// Set premium lifetime status
  static Future<void> setPremiumLifetime(bool hasLifetime) async {
    await _preferences.setBool(_keyPremiumLifetime, hasLifetime);
  }

  /// Get pinned good days ids
  static List<String> get goodDaysPinnedIds {
    return _preferences.getStringList(_keyGoodDaysPinnedIds) ?? <String>[];
  }

  /// Save pinned good days ids
  static Future<void> setGoodDaysPinnedIds(List<String> ids) async {
    await _preferences.setStringList(_keyGoodDaysPinnedIds, ids);
  }

  /// Debug method to print current storage state
  static void debugPrintState() {
    print('🔍 StorageService Debug:');
    print('  - isFirstTime: $isFirstTime');
    print('  - isOnboardingCompleted: $isOnboardingCompleted');
    print('  - isLoggedIn: $isLoggedIn');
    print('  - isFirstTimeLogin: $isFirstTimeLogin');
    print('  - userToken: ${userToken != null ? "exists" : "null"}');
    print('  - horoscopeSheetsCount: $horoscopeSheetsCount');
    print('  - hasPremiumLifetime: $hasPremiumLifetime');
    print('  - nextRoute: ${getNextRoute()}');
    print('  - all keys: ${_preferences.getKeys()}');
  }

  /// Get the next route based on user state
  static String getNextRoute() {
    // If first time or onboarding not completed -> go to onboarding
    if (isFirstTime || !isOnboardingCompleted) {
      return '/onboarding';
    }

    // If onboarding completed but not logged in -> go to login
    if (!isLoggedIn) {
      return '/login';
    }

    // If logged in -> go to main screen (with bottom navigation)
    return '/main';
  }
}

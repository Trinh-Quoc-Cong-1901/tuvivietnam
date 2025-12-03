import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static late SharedPreferences _preferences;

  // Storage keys
  static const String _keyIsFirstTime = 'is_first_time';
  static const String _keyOnboardingCompleted = 'onboarding_completed';
  static const String _keyIsLoggedIn = 'is_logged_in';
  static const String _keyUserToken = 'user_token';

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

  /// Save login status and token
  static Future<void> saveLoginData(String token) async {
    await _preferences.setBool(_keyIsLoggedIn, true);
    await _preferences.setString(_keyUserToken, token);
  }

  /// Logout user
  static Future<void> logout() async {
    await _preferences.setBool(_keyIsLoggedIn, false);
    await _preferences.remove(_keyUserToken);
  }

  /// Reset all onboarding related flags (for testing)
  static Future<void> resetOnboarding() async {
    await _preferences.setBool(_keyIsFirstTime, true);
    await _preferences.setBool(_keyOnboardingCompleted, false);
  }

  /// Clear all app data (for testing)
  static Future<void> clearAllData() async {
    await _preferences.clear();
  }

  /// Debug method to print current storage state
  static void debugPrintState() {
    print('🔍 StorageService Debug:');
    print('  - isFirstTime: $isFirstTime');
    print('  - isOnboardingCompleted: $isOnboardingCompleted');
    print('  - isLoggedIn: $isLoggedIn');
    print('  - userToken: ${userToken != null ? "exists" : "null"}');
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
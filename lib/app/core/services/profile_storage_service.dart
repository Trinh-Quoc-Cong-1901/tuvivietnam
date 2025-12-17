import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Profile Storage Service - riêng biệt với horoscope storage
/// Lưu thông tin profile chỉnh sửa mà không ảnh hưởng đến _buildActiveSheetCard
class ProfileStorageService {
  static const String _profileKey = 'edited_profile_data';

  static ProfileStorageService? _instance;
  static ProfileStorageService get instance {
    _instance ??= ProfileStorageService._internal();
    return _instance!;
  }

  ProfileStorageService._internal();

  /// Save edited profile data (separate from horoscope data)
  Future<void> saveProfileData(Map<String, dynamic> profileData) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = jsonEncode(profileData);
      await prefs.setString(_profileKey, jsonString);
      print('✅ Profile data saved to separate storage');
    } catch (e) {
      print('❌ Error saving profile data: $e');
      throw Exception('Failed to save profile data');
    }
  }

  /// Load edited profile data (if exists)
  Future<Map<String, dynamic>?> loadProfileData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_profileKey);

      if (jsonString != null) {
        final data = jsonDecode(jsonString) as Map<String, dynamic>;
        print('✅ Profile data loaded from separate storage');
        return data;
      }

      print('ℹ️ No edited profile data found');
      return null;
    } catch (e) {
      print('❌ Error loading profile data: $e');
      return null;
    }
  }

  /// Check if user has edited profile data
  Future<bool> hasEditedProfile() async {
    final data = await loadProfileData();
    return data != null;
  }

  /// Clear edited profile data
  Future<void> clearProfileData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_profileKey);
      print('✅ Profile data cleared');
    } catch (e) {
      print('❌ Error clearing profile data: $e');
    }
  }
}
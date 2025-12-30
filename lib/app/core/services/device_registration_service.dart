import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:http/http.dart' as http;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/app_config.dart';

/// Service để đăng ký device với backend
class DeviceRegistrationService {
  static const String _deviceRegisteredKey = 'device_registered';
  static const String _cachedDeviceIdKey = 'cached_device_id';

  static SharedPreferences? _prefs;

  /// Initialize SharedPreferences
  static Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  /// Kiểm tra đã đăng ký device chưa
  static bool get isDeviceRegistered {
    return _prefs?.getBool(_deviceRegisteredKey) ?? false;
  }

  /// Mark device đã được đăng ký
  static Future<void> _markDeviceRegistered() async {
    await _prefs?.setBool(_deviceRegisteredKey, true);
  }

  /// Get device ID (cache để consistent)
  static Future<String> getDeviceId() async {
    // Ensure prefs is initialized
    await init();

    // Try get cached device ID first
    String? cachedId = _prefs?.getString(_cachedDeviceIdKey);
    if (cachedId != null && cachedId.isNotEmpty) {
      return cachedId;
    }

    // Generate new device ID
    final deviceInfo = DeviceInfoPlugin();
    String deviceId;

    try {
      if (Platform.isAndroid) {
        final androidInfo = await deviceInfo.androidInfo;
        deviceId = 'android_${androidInfo.id}_${androidInfo.model}_${DateTime.now().millisecondsSinceEpoch}';
      } else if (Platform.isIOS) {
        final iosInfo = await deviceInfo.iosInfo;
        deviceId = 'ios_${iosInfo.identifierForVendor}_${iosInfo.model}_${DateTime.now().millisecondsSinceEpoch}';
      } else {
        deviceId = 'unknown_${DateTime.now().millisecondsSinceEpoch}';
      }

      // Cache device ID
      await _prefs?.setString(_cachedDeviceIdKey, deviceId);
      return deviceId;
    } catch (e) {
      debugPrint('❌ Error getting device info: $e');
      // Fallback device ID
      deviceId = 'fallback_${DateTime.now().millisecondsSinceEpoch}';
      await _prefs?.setString(_cachedDeviceIdKey, deviceId);
      return deviceId;
    }
  }

  /// Gọi API đăng ký device (anonymous)
  static Future<bool> registerDeviceAnonymous() async {
    if (isDeviceRegistered) {
      debugPrint('✅ Device already registered, skipping');
      return true;
    }

    try {
      final deviceId = await getDeviceId();

      debugPrint('📱 Registering anonymous device...');
      debugPrint('   - Device ID: $deviceId');

      final response = await _callDeviceAPI(
        deviceId: deviceId,
        firebaseUid: null,
        providerType: null,
      );

      if (response) {
        await _markDeviceRegistered();
        debugPrint('✅ Anonymous device registration successful');
      }

      return response;
    } catch (e) {
      debugPrint('❌ Anonymous device registration failed: $e');
      return false;
    }
  }

  /// Gọi API đăng ký device với Google account
  static Future<bool> registerDeviceWithGoogle(User firebaseUser) async {
    try {
      final deviceId = await getDeviceId();

      debugPrint('📱 Registering device with Google account...');
      debugPrint('   - Device ID: $deviceId');
      debugPrint('   - Firebase UID: ${firebaseUser.uid}');
      debugPrint('   - Provider: google');

      final response = await _callDeviceAPI(
        deviceId: deviceId,
        firebaseUid: firebaseUser.uid,
        providerType: 'google',
      );

      if (response) {
        // Update registration status
        await _markDeviceRegistered();
        debugPrint('✅ Google device registration successful');
      }

      return response;
    } catch (e) {
      debugPrint('❌ Google device registration failed: $e');
      return false;
    }
  }

  /// Internal method để gọi API
  static Future<bool> _callDeviceAPI({
    required String deviceId,
    String? firebaseUid,
    String? providerType,
  }) async {
    try {
      final url = '${AppConfig.authBaseUrl}/api/device/lasos';

      final payload = {
        'device_id': deviceId,
        if (firebaseUid != null) 'firebase_uid': firebaseUid,
        if (providerType != null) 'provider_type': providerType,
      };

      debugPrint('🌐 Calling device registration API...');
      debugPrint('   - URL: $url');
      debugPrint('   - Payload: $payload');

      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          // Note: Authorization header would be added here if needed
        },
        body: jsonEncode(payload),
      ).timeout(const Duration(seconds: 15));

      debugPrint('📊 API Response:');
      debugPrint('   - Status: ${response.statusCode}');
      debugPrint('   - Body: ${response.body}');

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return true;
      } else {
        debugPrint('❌ API returned error status: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      debugPrint('❌ Device registration API call failed: $e');
      return false;
    }
  }

  /// Reset registration status (for testing)
  static Future<void> resetRegistrationForTesting() async {
    await init();
    await _prefs?.remove(_deviceRegisteredKey);
    await _prefs?.remove(_cachedDeviceIdKey);
    debugPrint('🔄 Device registration status reset');
  }

  /// Debug method để print device registration state
  static Future<void> debugPrintState() async {
    final deviceId = await getDeviceId();
    debugPrint('🔍 DeviceRegistrationService Debug:');
    debugPrint('  - isRegistered: $isDeviceRegistered');
    debugPrint('  - deviceId: $deviceId');
  }
}
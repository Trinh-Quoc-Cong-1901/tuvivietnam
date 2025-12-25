import 'package:flutter/foundation.dart';

/// Logger utility class for consistent logging throughout the app
/// Lớp tiện ích để ghi log đồng nhất trong ứng dụng
class LoggerUtils {
  static const String _appName = 'TuViDauSo';

  /// Log info message
  /// Ghi log thông tin
  static void info(String message, [dynamic data]) {
    if (kDebugMode) {
      print('[$_appName][INFO] $message${data != null ? ' - Data: $data' : ''}');
    }
  }

  /// Log error message
  /// Ghi log lỗi
  static void error(String message, [dynamic error, StackTrace? stackTrace]) {
    if (kDebugMode) {
      print('[$_appName][ERROR] $message${error != null ? ' - Error: $error' : ''}');
      if (stackTrace != null) {
        print('[$_appName][ERROR] StackTrace: $stackTrace');
      }
    }
  }

  /// Log warning message
  /// Ghi log cảnh báo
  static void warning(String message, [dynamic data]) {
    if (kDebugMode) {
      print('[$_appName][WARNING] $message${data != null ? ' - Data: $data' : ''}');
    }
  }

  /// Log debug message
  /// Ghi log debug
  static void debug(String message, [dynamic data]) {
    if (kDebugMode) {
      print('[$_appName][DEBUG] $message${data != null ? ' - Data: $data' : ''}');
    }
  }
}
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Snackbar utility class for displaying consistent messages
/// Lớp tiện ích để hiển thị thông báo đồng nhất
class SnackbarUtils {
  /// Show success snackbar
  /// Hiển thị thông báo thành công
  static void showSuccess(String message, {Duration? duration}) {
    Get.snackbar(
      'Thành công',
      message,
      backgroundColor: Colors.green.shade100,
      colorText: Colors.green.shade800,
      icon: const Icon(
        Icons.check_circle,
        color: Colors.green,
      ),
      snackPosition: SnackPosition.TOP,
      duration: duration ?? const Duration(seconds: 3),
      margin: const EdgeInsets.all(16),
      borderRadius: 8,
    );
  }

  /// Show error snackbar
  /// Hiển thị thông báo lỗi
  static void showError(String message, {Duration? duration}) {
    Get.snackbar(
      'Lỗi',
      message,
      backgroundColor: Colors.red.shade100,
      colorText: Colors.red.shade800,
      icon: const Icon(
        Icons.error,
        color: Colors.red,
      ),
      snackPosition: SnackPosition.TOP,
      duration: duration ?? const Duration(seconds: 4),
      margin: const EdgeInsets.all(16),
      borderRadius: 8,
    );
  }

  /// Show warning snackbar
  /// Hiển thị thông báo cảnh báo
  static void showWarning(String message, {Duration? duration}) {
    Get.snackbar(
      'Cảnh báo',
      message,
      backgroundColor: Colors.orange.shade100,
      colorText: Colors.orange.shade800,
      icon: const Icon(
        Icons.warning,
        color: Colors.orange,
      ),
      snackPosition: SnackPosition.TOP,
      duration: duration ?? const Duration(seconds: 3),
      margin: const EdgeInsets.all(16),
      borderRadius: 8,
    );
  }

  /// Show info snackbar
  /// Hiển thị thông báo thông tin
  static void showInfo(String message, {Duration? duration}) {
    Get.snackbar(
      'Thông tin',
      message,
      backgroundColor: Colors.blue.shade100,
      colorText: Colors.blue.shade800,
      icon: const Icon(
        Icons.info,
        color: Colors.blue,
      ),
      snackPosition: SnackPosition.TOP,
      duration: duration ?? const Duration(seconds: 3),
      margin: const EdgeInsets.all(16),
      borderRadius: 8,
    );
  }
}
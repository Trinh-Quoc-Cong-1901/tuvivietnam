import 'dart:io';
import 'package:flutter/material.dart';

/// Simple utility to check if device is iPad
class DeviceUtils {
  DeviceUtils._();

  /// Check if current device is iPad
  static bool get isIPad {
    if (!Platform.isIOS) return false;
    
    final data = MediaQueryData.fromView(WidgetsBinding.instance.platformDispatcher.views.first);
    final shortestSide = data.size.shortestSide;
    
    // iPad detection: shortest side >= 600dp
    return shortestSide >= 600;
  }
}
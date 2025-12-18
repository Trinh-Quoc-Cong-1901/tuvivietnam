import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

class HoroscopeImagePathResolver {
  static Directory? _cachedAppSupportDir;

  static Future<void> initialize() async {
    try {
      // Use different directory based on platform
      if (Platform.isAndroid) {
        // On Android, use getApplicationDocumentsDirectory instead
        _cachedAppSupportDir = await getApplicationDocumentsDirectory();
      } else {
        // On iOS, use getApplicationSupportDirectory
        _cachedAppSupportDir = await getApplicationSupportDirectory();
      }

      final imagesDir = Directory('${_cachedAppSupportDir!.path}/horoscope_images');
      if (!await imagesDir.exists()) {
        await imagesDir.create(recursive: true);
      }

      debugPrint('✅ HoroscopeImagePathResolver initialized: ${_cachedAppSupportDir!.path}');
    } catch (e) {
      debugPrint('❌ Error initializing HoroscopeImagePathResolver: $e');
      // Fallback to temporary directory
      try {
        _cachedAppSupportDir = await getTemporaryDirectory();
        final imagesDir = Directory('${_cachedAppSupportDir!.path}/horoscope_images');
        if (!await imagesDir.exists()) {
          await imagesDir.create(recursive: true);
        }
        debugPrint('✅ HoroscopeImagePathResolver fallback initialized: ${_cachedAppSupportDir!.path}');
      } catch (fallbackError) {
        debugPrint('❌ Error with fallback directory: $fallbackError');
        rethrow;
      }
    }
  }

  static Directory get appSupportDir {
    if (_cachedAppSupportDir == null) {
      throw Exception('HoroscopeImagePathResolver not initialized! Call initialize() first.');
    }
    return _cachedAppSupportDir!;
  }

  static File? resolveToFile(String? storedPath) {
    if (storedPath == null || storedPath.isEmpty || _cachedAppSupportDir == null) {
      return null;
    }

    try {
      if (!storedPath.startsWith('/')) {
        final absolutePath = '${_cachedAppSupportDir!.path}/$storedPath';
        final file = File(absolutePath);
        return file.existsSync() ? file : null;
      }

      final file = File(storedPath);
      if (file.existsSync()) {
        return file;
      }

      final filename = storedPath.split('/').last;
      final newPath = '${_cachedAppSupportDir!.path}/horoscope_images/$filename';
      final newFile = File(newPath);
      return newFile.existsSync() ? newFile : null;
    } catch (e) {
      debugPrint('❌ Error resolving file path: $e');
      return null;
    }
  }

  static String toRelativePath(String absolutePath) {
    final parts = absolutePath.split('/');
    final horoscopeIndex = parts.lastIndexOf('horoscope_images');

    if (horoscopeIndex != -1 && horoscopeIndex < parts.length - 1) {
      return parts.sublist(horoscopeIndex).join('/');
    }

    return 'horoscope_images/${parts.last}';
  }

  static (String absolutePath, String relativePath) getPathForNewImage(String filename) {
    if (_cachedAppSupportDir == null) {
      throw Exception('HoroscopeImagePathResolver not initialized! Call initialize() first.');
    }
    final relativePath = 'horoscope_images/$filename';
    final absolutePath = '${_cachedAppSupportDir!.path}/$relativePath';
    return (absolutePath, relativePath);
  }
}
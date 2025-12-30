import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:firebase_core/firebase_core.dart';

import 'app/routes/app_pages.dart';
import 'app/core/constants/app_theme.dart';
import 'app/core/services/storage_service.dart';
import 'app/core/services/premium_service.dart';
import 'app/core/services/device_registration_service.dart';
import 'app/core/services/horoscope_premium_service.dart';
import 'app/core/services/compatibility_premium_service.dart';
import 'app/core/controllers/premium_controller.dart';
import 'app/core/utils/horoscope_image_path_resolver.dart';
import 'firebase_options.dart';

void main() async {
  // Ensure Flutter binding is initialized
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize storage service
  await StorageService.init();

  // Initialize device registration service
  await DeviceRegistrationService.init();

  // Initialize Firebase
  if (Firebase.apps.isEmpty) {
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    } on FirebaseException catch (e) {
      if (e.code != 'duplicate-app') {
        rethrow;
      }
    }
  }

  // Initialize horoscope image path resolver
  try {
    await HoroscopeImagePathResolver.initialize();
  } catch (e) {
    debugPrint('⚠️ Warning: Could not initialize HoroscopeImagePathResolver: $e');
    debugPrint('📝 App will continue but horoscope image caching may not work properly');
  }

  // Initialize and register premium service globally
  Get.put(PremiumService(), permanent: true);
  debugPrint('✅ PremiumService initialized and registered globally');

  // Initialize and register premium controller globally
  Get.put(PremiumController(), permanent: true);
  debugPrint('✅ PremiumController initialized and registered globally');

  // Initialize and register horoscope premium service globally
  Get.put(HoroscopePremiumService(), permanent: true);
  debugPrint('✅ HoroscopePremiumService initialized and registered globally');

  // Initialize and register compatibility premium service globally
  Get.put(CompatibilityPremiumService(), permanent: true);
  debugPrint('✅ CompatibilityPremiumService initialized and registered globally');

  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812), // iPhone 12/13 design size
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return GetMaterialApp(
          title: 'Xem Tử Vi',
          initialRoute: AppPages.INITIAL,
          getPages: AppPages.routes,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: ThemeMode.light, // Có thể thay đổi thành ThemeMode.system để follow system theme
        );
      },
    );
  }
}

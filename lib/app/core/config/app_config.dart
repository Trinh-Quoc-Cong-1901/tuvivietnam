class AppConfig {
  // API Configuration
  static const String baseApiUrl = 'https://cloudrun-v2.xemlicham.com';
  static const int apiTimeout = 45000; // Increased from 30s to 45s for generate-field calls
  static const String authBaseUrl = 'http://192.168.1.19:8000';

  // Horoscope API Configuration (New)
  static const String horoscopeImageApiUrl = 'http://192.168.1.19:8000';


  // Horoscope Interpretation API Configuration
  static const String horoscopeInterpretationApiUrl = 'https://cloudrun-v2.xemlicham.com/api/tu-vi';

  // App Information
  static const String appName = 'Tử Vi Việt Nam';
  static const String appVersion = '1.0.0';
}

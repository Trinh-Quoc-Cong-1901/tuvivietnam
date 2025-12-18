class AppConfig {
  // API Configuration
  static const String baseApiUrl = 'https://cloudrun-v2.xemlicham.com';
  static const int apiTimeout = 30000;

  // Horoscope API Configuration
  static const String horoscopeImageApiUrl = 'http://168.119.14.32/laso';
  static const String horoscopeImageApiToken = 'Bearer 1|E6Un4E6lwhJYGESEZUuGQphdxOxC1rWzAJUbrY7uf5f3c673';

  // Horoscope Interpretation API Configuration
  static const String horoscopeInterpretationApiUrl = 'https://cloudrun-v2.xemlicham.com/api/tu-vi';

  // App Information
  static const String appName = 'Tử Vi Việt Nam';
  static const String appVersion = '1.0.0';
}
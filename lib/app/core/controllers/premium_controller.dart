import 'package:get/get.dart';
import '../services/storage_service.dart';

/// Global controller to manage premium status reactively
class PremiumController extends GetxController {
  static PremiumController get instance => Get.find<PremiumController>();

  // Reactive variables
  final RxBool _hasPremiumLifetime = false.obs;
  final RxInt _horoscopeSheetsCount = 0.obs;

  // Getters
  bool get hasPremiumLifetime => _hasPremiumLifetime.value;
  int get horoscopeSheetsCount => _horoscopeSheetsCount.value;

  /// Check if user has any premium access
  bool get hasPremiumAccess {
    return hasPremiumLifetime || horoscopeSheetsCount > 0;
  }

  /// Get premium status enum
  PremiumStatus get premiumStatus {
    if (hasPremiumLifetime) {
      return PremiumStatus.unlimited;
    }

    if (horoscopeSheetsCount > 0) {
      return PremiumStatus.limited;
    }

    return PremiumStatus.free;
  }

  @override
  void onInit() {
    super.onInit();
    // Load initial data
    _loadPremiumData();
  }

  /// Load premium data from storage
  void _loadPremiumData() {
    _hasPremiumLifetime.value = StorageService.hasPremiumLifetime;
    _horoscopeSheetsCount.value = StorageService.horoscopeSheetsCount;

    print('🔄 Premium data loaded: lifetime=${_hasPremiumLifetime.value}, sheets=${_horoscopeSheetsCount.value}');
  }

  /// Refresh premium data from storage
  void refreshPremiumData() {
    _loadPremiumData();
    print('✅ Premium data refreshed');
  }

  /// Set premium lifetime status
  Future<void> setPremiumLifetime(bool hasLifetime) async {
    await StorageService.setPremiumLifetime(hasLifetime);
    _hasPremiumLifetime.value = hasLifetime;
    print('✅ Premium lifetime updated: $hasLifetime');
  }

  /// Add horoscope sheets
  Future<void> addHoroscopeSheets(int count) async {
    await StorageService.addHoroscopeSheets(count);
    _horoscopeSheetsCount.value = StorageService.horoscopeSheetsCount;
    print('✅ Horoscope sheets added: $count, total: ${_horoscopeSheetsCount.value}');
  }

  /// Set horoscope sheets count
  Future<void> setHoroscopeSheetsCount(int count) async {
    await StorageService.setHoroscopeSheetsCount(count);
    _horoscopeSheetsCount.value = count;
    print('✅ Horoscope sheets count set: $count');
  }

  /// Use one horoscope sheet (giảm 1 lá số premium)
  Future<bool> useHoroscopeSheet() async {
    if (_horoscopeSheetsCount.value <= 0) {
      print('❌ No horoscope sheets available to use');
      return false;
    }

    final newCount = _horoscopeSheetsCount.value - 1;
    await StorageService.setHoroscopeSheetsCount(newCount);
    _horoscopeSheetsCount.value = newCount;

    print('✅ Used 1 horoscope sheet, remaining: $newCount');
    return true;
  }
}

/// Premium status enum
enum PremiumStatus {
  free,      // Miễn phí
  limited,   // Hữu hạn
  unlimited, // Vô hạn
}
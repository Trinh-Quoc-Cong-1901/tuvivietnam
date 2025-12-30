import 'dart:async';
import 'package:get/get.dart';
import '../services/storage_service.dart';
import '../services/premium_service.dart';

/// Global controller to manage premium status reactively
/// Now syncs with PremiumService as single source of truth
class PremiumController extends GetxController {
  static PremiumController get instance => Get.find<PremiumController>();

  // PremiumService instance
  PremiumService get _premiumService => PremiumService.instance;

  // Stream subscription for listening to PremiumService changes
  StreamSubscription? _premiumStatusSubscription;

  // Reactive variables - synced from PremiumService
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
    // Sync with PremiumService initially
    _syncWithPremiumService();

    // Setup listener for PremiumService changes
    _setupPremiumServiceListener();
  }

  @override
  void onClose() {
    _premiumStatusSubscription?.cancel();
    super.onClose();
  }

  /// Setup listener for PremiumService changes
  void _setupPremiumServiceListener() {
    // Listen to PremiumService status changes
    _premiumStatusSubscription = _premiumService.premiumStatusRx.listen((premiumStatus) {
      _syncWithPremiumService();
      print('🔄 PremiumController auto-updated from PremiumService change');
    });
  }

  /// Sync data with PremiumService (single source of truth)
  void _syncWithPremiumService() {
    final premiumStatus = _premiumService.premiumStatus;

    // Update lifetime status
    _hasPremiumLifetime.value = premiumStatus.isLifetime;

    // Update sheet count - use totalSlots from PremiumService
    if (premiumStatus.totalSlots == -1) {
      // Lifetime = unlimited
      _horoscopeSheetsCount.value = 999;
    } else {
      _horoscopeSheetsCount.value = premiumStatus.totalSlots;
    }

    print('🔄 PremiumController synced with PremiumService:');
    print('   - Lifetime: ${_hasPremiumLifetime.value}');
    print('   - Sheets: ${_horoscopeSheetsCount.value}');
    print('   - Status: ${this.premiumStatus}');
  }

  /// Refresh premium data from PremiumService
  void refreshPremiumData() {
    _syncWithPremiumService();
    print('✅ Premium data refreshed from PremiumService');
  }

  /// Reset premium status to default (for testing)
  Future<void> resetPremiumStatusForTesting() async {
    await _premiumService.resetPremiumStatusForTesting();
    _syncWithPremiumService();
    print('🔄 Premium status reset via controller');
  }

  /// Set premium lifetime status (delegates to PremiumService)
  Future<void> setPremiumLifetime(bool hasLifetime) async {
    // Note: This should be handled by PremiumService purchase flow
    // For now, update storage but main logic should be in PremiumService
    await StorageService.setPremiumLifetime(hasLifetime);
    _syncWithPremiumService();
    print('✅ Premium lifetime updated via controller: $hasLifetime');
  }

  /// Add horoscope sheets (delegates to PremiumService)
  Future<void> addHoroscopeSheets(int count) async {
    // Note: This should be handled by PremiumService purchase flow
    await StorageService.addHoroscopeSheets(count);
    _syncWithPremiumService();
    print('✅ Horoscope sheets added via controller: $count');
  }

  /// Set horoscope sheets count (delegates to PremiumService)
  Future<void> setHoroscopeSheetsCount(int count) async {
    // Note: This should be handled by PremiumService purchase flow
    await StorageService.setHoroscopeSheetsCount(count);
    _syncWithPremiumService();
    print('✅ Horoscope sheets count set via controller: $count');
  }

  /// Use one horoscope sheet (delegates to PremiumService)
  Future<bool> useHoroscopeSheet() async {
    // Use PremiumService consumeSlot method instead
    final success = await _premiumService.consumeSlot();

    if (success) {
      // Sync after successful consumption
      _syncWithPremiumService();
      print('✅ Used 1 horoscope sheet via PremiumService');
    } else {
      print('❌ Failed to use horoscope sheet via PremiumService');
    }

    return success;
  }
}

/// Premium status enum
enum PremiumStatus {
  free,      // Miễn phí
  limited,   // Hữu hạn
  unlimited, // Vô hạn
}
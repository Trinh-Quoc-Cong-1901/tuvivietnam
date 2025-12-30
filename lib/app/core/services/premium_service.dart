import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../models/premium_models.dart';
import '../helpers/quota_helper.dart';

// 🧪 DEBUG MODE - Set true để test purchase flow logic mà không cần real store
const bool _kEnableDebugMode = true; // ← ENABLED - For testing purchase without real store

// 🎯 LIFETIME QUOTA CONFIG
const int _kLifetimeMonthlyLimit = 30; // Production: 30 lá số/tháng

/// Service để quản lý trạng thái premium và In-App Purchase
class PremiumService extends GetxService {
  static PremiumService get instance => Get.find<PremiumService>();

  // IAP instance
  final InAppPurchase _iap = InAppPurchase.instance;
  late StreamSubscription<List<PurchaseDetails>> _subscription;

  // 🌐 Network connectivity listener
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;
  bool _wasOffline = false;

  // Debug mode helper
  bool get _isDebugMode => _kEnableDebugMode && kDebugMode;

  // SharedPreferences
  late SharedPreferences _prefs;
  static const String _premiumKey = 'premium_status_v2';
  // static const String _processedTransactionsKey = 'processed_transactions_v1';
  // static const String _pendingPurchaseKey = 'pending_purchase_ios';
  static const String _appFirstLaunchKey = 'app_first_launch_timestamp';

  // Observable states
  final Rx<PremiumStatus> _premiumStatus = PremiumStatus().obs;
  final RxBool isStoreAvailable = false.obs;
  final RxBool isLoadingProducts = false.obs;
  final RxBool isPurchasing = false.obs;
  final RxBool isRestoring = false.obs;
  final RxBool isRestoreCooldown = false.obs;
  final RxList<PremiumPlan> availablePlans = <PremiumPlan>[].obs;

  // 🔒 Cooldown timer for restore button
  Timer? _restoreCooldownTimer;
  static const Duration _restoreCooldown = Duration(seconds: 3);

  // 🎯 LIFETIME QUOTA TRACKING
  QuotaData? _lifetimeQuota;

  /// Lấy trạng thái premium hiện tại
  PremiumStatus get premiumStatus => _premiumStatus.value;

  /// TASK C: Expose Rx để có thể listen thay đổi từ bên ngoài
  Rx<PremiumStatus> get premiumStatusRx => _premiumStatus;

  /// Kiểm tra user có premium hay không
  bool get isPremium {
    final slots = _premiumStatus.value.totalSlots;
    return slots > 0 || slots == -1;
  }

  /// Lấy tổng số slot lá số user có
  int get totalSlots => _premiumStatus.value.totalSlots;

  /// Kiểm tra có phải lifetime không
  bool get isLifetime => _premiumStatus.value.isLifetime;

  /// Lấy số slot còn lại (để hiển thị UI)
  int get remainingSlots => _premiumStatus.value.totalSlots;

  /// Get lifetime quota data (for display/check)
  QuotaData? getLifetimeQuota() => _lifetimeQuota;

  /// Set navigation source for post-purchase routing
  String? _navigationSource;
  void setNavigationSource(String? source) {
    _navigationSource = source;
    if (_isDebugMode) debugPrint('🎯 Navigation source ${source != null ? "set to: \$source" : "cleared"}');
  }

  /// Kiểm tra user có thể tạo lá số mới không
  bool canCreateNewLaSo() {
    // Lifetime: check quota
    if (_premiumStatus.value.isLifetime) {
      if (_lifetimeQuota == null) {
        if (_isDebugMode) debugPrint('⚠️ Lifetime user but quota not initialized, allowing...');
        return true;
      }

      if (_lifetimeQuota!.shouldReset()) {
        return true;
      }

      return !_lifetimeQuota!.isExceeded;
    }

    return _premiumStatus.value.totalSlots > 0;
  }

  /// Consume 1 slot sau khi tạo lá số thành công
  Future<bool> consumeSlot() async {
    // Lifetime: consume quota instead of slots
    if (_premiumStatus.value.isLifetime) {
      if (_lifetimeQuota == null) {
        if (_isDebugMode) debugPrint('⚠️ Lifetime user but quota not initialized!');
        _lifetimeQuota = QuotaData(
          limit: _kLifetimeMonthlyLimit,
          used: 0,
          resetAt: _getNextMonthSameDay(DateTime.now()),
        );
      }

      if (_lifetimeQuota!.shouldReset()) {
        if (_isDebugMode) debugPrint('🔄 Quota period expired, resetting...');
        _lifetimeQuota = QuotaData(
          limit: _kLifetimeMonthlyLimit,
          used: 0,
          resetAt: _getNextMonthSameDay(DateTime.now()),
        );
      }

      if (_lifetimeQuota!.isExceeded) {
        if (_isDebugMode) debugPrint('❌ Lifetime monthly quota exceeded: ${_lifetimeQuota!.used}/${_lifetimeQuota!.limit}');
        return false;
      }

      _lifetimeQuota = QuotaData(
        limit: _lifetimeQuota!.limit,
        used: _lifetimeQuota!.used + 1,
        resetAt: _lifetimeQuota!.resetAt,
      );

      if (_isDebugMode) debugPrint('✅ Lifetime quota consumed: ${_lifetimeQuota!.used}/${_lifetimeQuota!.limit}');
      return true;
    }

    final currentSlots = _premiumStatus.value.totalSlots;

    if (currentSlots <= 0) {
      if (_isDebugMode) debugPrint('❌ No slots remaining');
      return false;
    }

    // Giảm 1 slot
    _premiumStatus.value = _premiumStatus.value.copyWith(
      totalSlots: currentSlots - 1,
    );

    // Save to storage
    _savePremiumStatus();

    if (_isDebugMode) debugPrint('✅ Slot consumed. Remaining: ${_premiumStatus.value.totalSlots}');
    return true;
  }

  // Retry timer for restoring premium
  Timer? _retryTimer;
  bool _isDisposed = false;

  // ✨ PURCHASE TRACKING
  String? _expectedProductId;
  DateTime? _purchaseInitiatedAt;

  // 🔒 Track last processed purchase
  String? _lastProcessedProductId;
  DateTime? _lastProcessedTime;

  // 🔥 PURCHASE TIMEOUT
  Timer? _purchaseTimeoutTimer;

  @override
  void onInit() {
    super.onInit();
    _initializeService();
    // _setupConnectivityListener(); // TODO: Tạm comment để tránh infinite logs
  }

  @override
  void onClose() {
    _isDisposed = true;
    _subscription.cancel();
    _connectivitySubscription?.cancel();
    _retryTimer?.cancel();
    _retryTimer = null;
    _purchaseTimeoutTimer?.cancel();
    _purchaseTimeoutTimer = null;
    _restoreCooldownTimer?.cancel();
    _restoreCooldownTimer = null;
    super.onClose();
  }

  /// Get same day next month
  DateTime _getNextMonthSameDay(DateTime from) {
    final targetYear = from.month == 12 ? from.year + 1 : from.year;
    final targetMonth = from.month == 12 ? 1 : from.month + 1;

    final lastDayOfTargetMonth = DateTime(targetYear, targetMonth + 1, 0).day;
    final targetDay = from.day > lastDayOfTargetMonth ? lastDayOfTargetMonth : from.day;

    return DateTime(targetYear, targetMonth, targetDay, from.hour, from.minute, from.second);
  }

  /// 🌐 Setup connectivity listener
  void _setupConnectivityListener() {
    // TODO: Tạm comment để tránh infinite logs
    // _connectivitySubscription = Connectivity().onConnectivityChanged.listen((results) async {
    //   final hasConnection = results.any((result) => result != ConnectivityResult.none);

    //   if (_wasOffline && hasConnection) {
    //     debugPrint('🌐 Network reconnected! Auto-recovering...');
    //     await _checkPendingTransactionsOnNetworkReconnect();
    //   }

    //   _wasOffline = !hasConnection;
    // });

    debugPrint('✅ Connectivity listener setup (disabled)');
  }

  /// 🔥 Aggressive transaction recovery on network reconnect
  Future<void> _checkPendingTransactionsOnNetworkReconnect() async {
    try {
      debugPrint('⚡️ FAST RECOVERY: Checking for stuck transactions...');
      await _iap.restorePurchases();
      debugPrint('✅ Fast recovery check completed');
    } catch (e) {
      debugPrint('⚠️ Fast recovery failed: \$e');
    }
  }

  /// Initialize service với IAP
  Future<void> _initializeService() async {
    try {
      // 1. Initialize SharedPreferences
      _prefs = await SharedPreferences.getInstance();
      if (_isDebugMode) debugPrint('✅ SharedPreferences initialized');

      // 1.5. Track app first launch
      if (!_prefs.containsKey(_appFirstLaunchKey)) {
        final now = DateTime.now().millisecondsSinceEpoch;
        await _prefs.setInt(_appFirstLaunchKey, now);
        if (_isDebugMode) debugPrint('📱 App first launch recorded: \$now');
      }

      // 2. Load premium status from local storage
      _loadPremiumStatus();

      // 3. Check store availability
      bool available;
      if (_isDebugMode) {
        // In debug mode, fake availability but don't use real IAP services
        available = true;
        debugPrint('🧪 [DEBUG MODE] Mock store available = true (no real IAP calls)');
      } else {
        available = await _iap.isAvailable();
        debugPrint('📱 Store available: \$available');
      }
      isStoreAvailable.value = available;

      // 4. Setup purchase stream listener (ONLY if NOT in debug mode)
      if (!_isDebugMode) {
        _setupPurchaseListener();
      } else {
        debugPrint('🧪 [DEBUG MODE] Skipping real purchase stream setup');
      }

      // 5. Load products from store (ONLY if NOT in debug mode)
      if (available && !_isDebugMode) {
        await _loadProducts();
      } else if (_isDebugMode) {
        debugPrint('🧪 [DEBUG MODE] Using mock products, skipping real store load');
        // Load mock plans for testing
        availablePlans.value = PremiumPlan.getDefaultPlans();
      } else {
        debugPrint('⚠️ Store not available, skipping product load');
      }

      if (_isDebugMode) {
        debugPrint('✅ PremiumService initialized in DEBUG MODE (no real IAP)');
      } else {
        debugPrint('✅ PremiumService initialized');
      }
    } catch (e) {
      debugPrint('❌ Error initializing PremiumService: \$e');
    }
  }

  /// Setup purchase stream listener
  void _setupPurchaseListener() {
    _subscription = _iap.purchaseStream.listen(
      _handlePurchaseUpdate,
      onError: (error) {
        debugPrint('❌ Purchase stream error: \$error');
      },
    );
    debugPrint('✅ Purchase stream listener setup');
  }

  /// Handle purchase updates
  Future<void> _handlePurchaseUpdate(List<PurchaseDetails> purchases) async {
    for (final purchase in purchases) {
      await _handleSinglePurchase(purchase);
    }
  }

  /// Handle single purchase
  Future<void> _handleSinglePurchase(PurchaseDetails purchase) async {
    debugPrint('🔄 Processing purchase: \${purchase.productID} - \${purchase.status}');

    try {
      switch (purchase.status) {
        case PurchaseStatus.pending:
          debugPrint('⏳ Purchase pending: \${purchase.productID}');
          break;

        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          await _processPurchase(purchase);
          break;

        case PurchaseStatus.error:
          debugPrint('❌ Purchase error: \${purchase.error}');
          _handlePurchaseError(purchase);
          break;

        case PurchaseStatus.canceled:
          debugPrint('🚫 Purchase canceled: \${purchase.productID}');
          _handlePurchaseCanceled();
          break;
      }

      // Complete the purchase
      if (purchase.pendingCompletePurchase) {
        await _iap.completePurchase(purchase);
      }
    } catch (e) {
      debugPrint('❌ Error handling purchase \${purchase.productID}: \$e');
    }
  }

  /// Process successful purchase
  Future<void> _processPurchase(PurchaseDetails purchase) async {
    try {
      debugPrint('✅ Processing successful purchase: \${purchase.productID}');

      // Find the plan type from product ID
      final planType = _getPlanTypeFromProductId(purchase.productID);
      if (planType == null) {
        debugPrint('⚠️ Unknown product ID: \${purchase.productID}');
        return;
      }

      // Grant premium based on plan type
      await _grantPremium(planType);

      // Show success message
      _showPurchaseSuccess(planType);

      debugPrint('🎉 Purchase completed: \${purchase.productID}');
    } catch (e) {
      debugPrint('❌ Error processing purchase: \$e');
    } finally {
      isPurchasing.value = false;
    }
  }

  /// Get plan type from product ID
  PremiumPlanType? _getPlanTypeFromProductId(String productId) {
    try {
      return PremiumPlanType.values.firstWhere(
        (type) => type.productId == productId,
      );
    } catch (e) {
      return null;
    }
  }

  /// Grant premium based on plan type
  Future<void> _grantPremium(PremiumPlanType planType) async {
    final slots = planType.slotCount;

    debugPrint('🎯 Granting premium: \$planType (slots: \$slots)');

    if (slots == -1) {
      // Lifetime plan
      _premiumStatus.value = _premiumStatus.value.copyWith(
        isPremium: true,
        currentPlan: planType,
        totalSlots: -1,
      );

      // Initialize lifetime quota
      _lifetimeQuota = QuotaData(
        limit: _kLifetimeMonthlyLimit,
        used: 0,
        resetAt: _getNextMonthSameDay(DateTime.now()),
      );

      debugPrint('💎 Lifetime premium granted!');
    } else {
      // Regular plans - add slots
      final currentSlots = _premiumStatus.value.totalSlots;
      final newSlots = currentSlots + slots;

      _premiumStatus.value = _premiumStatus.value.copyWith(
        isPremium: true,
        currentPlan: planType,
        totalSlots: newSlots,
      );

      debugPrint('✅ Premium slots added: \$currentSlots + \$slots = \$newSlots');
    }

    // Save to storage
    _savePremiumStatus();

    debugPrint('🚀 Premium status updated: \${_premiumStatus.value.statusText}');
    debugPrint('📱 UI should now automatically update via Obx listener!');
  }

  /// Show purchase success message
  void _showPurchaseSuccess(PremiumPlanType planType) {
    Get.snackbar(
      'Mua thành công!',
      'Bạn đã mua \${planType.name} thành công.',
      backgroundColor: const Color(0xFF4CAF50),
      colorText: Colors.white,
      duration: const Duration(seconds: 3),
      snackPosition: SnackPosition.TOP,
    );
  }

  /// Handle purchase error
  void _handlePurchaseError(PurchaseDetails purchase) {
    isPurchasing.value = false;

    Get.snackbar(
      'Lỗi thanh toán',
      'Không thể hoàn thành giao dịch. Vui lòng thử lại.',
      backgroundColor: const Color(0xFFF44336),
      colorText: Colors.white,
      duration: const Duration(seconds: 3),
      snackPosition: SnackPosition.TOP,
    );
  }

  /// Handle purchase canceled
  void _handlePurchaseCanceled() {
    isPurchasing.value = false;

    Get.snackbar(
      'Đã hủy',
      'Giao dịch đã được hủy bỏ.',
      backgroundColor: const Color(0xFFFF9800),
      colorText: Colors.white,
      duration: const Duration(seconds: 2),
      snackPosition: SnackPosition.TOP,
    );
  }

  /// Load products from store
  Future<void> _loadProducts() async {
    if (!isStoreAvailable.value) {
      debugPrint('⚠️ Store not available, cannot load products');
      return;
    }

    try {
      isLoadingProducts.value = true;

      final productIds = PremiumPlanType.values.map((type) => type.productId).toSet();
      debugPrint('🛍️ Loading products: \$productIds');

      final response = await _iap.queryProductDetails(productIds);

      if (response.error != null) {
        debugPrint('❌ Error loading products: \${response.error}');
        return;
      }

      // Update plans with product details
      final plans = PremiumPlan.getDefaultPlans();
      final updatedPlans = plans.map((plan) {
        final productDetail = response.productDetails.firstWhere(
          (product) => product.id == plan.productId,
          orElse: () => throw StateError('Product not found'),
        );
        return plan.copyWith(productDetails: productDetail);
      }).toList();

      availablePlans.value = updatedPlans;
      debugPrint('✅ \${updatedPlans.length} products loaded successfully');
    } catch (e) {
      debugPrint('❌ Error loading products: \$e');
    } finally {
      isLoadingProducts.value = false;
    }
  }

  /// Purchase a plan
  Future<bool> purchase(PremiumPlan plan) async {
    debugPrint('🔍 [PURCHASE DEBUG] _kEnableDebugMode: $_kEnableDebugMode');
    debugPrint('🔍 [PURCHASE DEBUG] kDebugMode: $kDebugMode');
    debugPrint('🔍 [PURCHASE DEBUG] _isDebugMode: $_isDebugMode');
    debugPrint('🔍 [PURCHASE DEBUG] plan.productDetails == null: ${plan.productDetails == null}');

    if (isPurchasing.value) {
      debugPrint('⚠️ Purchase already in progress');
      return false;
    }

    // Debug mode: Skip product details check
    if (!_isDebugMode && plan.productDetails == null) {
      debugPrint('❌ No product details for plan: \${plan.productId}');
      Get.snackbar(
        'Lỗi',
        'Thông tin sản phẩm không khả dụng.',
        backgroundColor: const Color(0xFFF44336),
        colorText: Colors.white,
      );
      return false;
    }

    try {
      isPurchasing.value = true;
      _expectedProductId = plan.productId;
      _purchaseInitiatedAt = DateTime.now();

      debugPrint('🛒 Initiating purchase: \${plan.productId}');

      bool success;
      if (_isDebugMode) {
        debugPrint('🧪 [DEBUG MODE] Simulating purchase success');
        // Simulate successful purchase in debug mode
        await Future.delayed(const Duration(seconds: 2));
        await _grantPremium(plan.type);
        _showPurchaseSuccess(plan.type);
        isPurchasing.value = false;
        success = true;
      } else {
        final purchaseParam = PurchaseParam(productDetails: plan.productDetails!);
        success = await _iap.buyNonConsumable(purchaseParam: purchaseParam);
      }

      if (!success) {
        debugPrint('❌ Failed to initiate purchase');
        isPurchasing.value = false;
        return false;
      }

      // Start purchase timeout timer (only in real mode)
      if (!_isDebugMode) {
        _startPurchaseTimeout();
      }

      debugPrint('✅ Purchase initiated successfully');
      return true;
    } catch (e) {
      debugPrint('❌ Error purchasing plan: \$e');
      isPurchasing.value = false;

      Get.snackbar(
        'Lỗi',
        'Không thể bắt đầu giao dịch. Vui lòng thử lại.',
        backgroundColor: const Color(0xFFF44336),
        colorText: Colors.white,
      );
      return false;
    }
  }

  /// Start purchase timeout timer
  void _startPurchaseTimeout() {
    _purchaseTimeoutTimer?.cancel();
    _purchaseTimeoutTimer = Timer(const Duration(minutes: 2), () {
      if (isPurchasing.value) {
        debugPrint('⏰ Purchase timeout reached');
        isPurchasing.value = false;

        Get.snackbar(
          'Timeout',
          'Giao dịch mất quá nhiều thời gian. Vui lòng kiểm tra lại.',
          backgroundColor: const Color(0xFFFF9800),
          colorText: Colors.white,
        );
      }
    });
  }

  /// Restore purchases
  Future<void> restorePurchases() async {
    if (isRestoring.value || isRestoreCooldown.value) {
      debugPrint('⚠️ Restore already in progress or in cooldown');
      return;
    }

    try {
      isRestoring.value = true;
      debugPrint('🔄 Restoring purchases...');

      if (_isDebugMode) {
        debugPrint('🧪 [DEBUG MODE] Simulating restore');
        await Future.delayed(const Duration(seconds: 1));
      } else {
        await _iap.restorePurchases();
      }

      // Start cooldown
      _startRestoreCooldown();

      Get.snackbar(
        'Khôi phục',
        'Đã kiểm tra giao dịch đã mua.',
        backgroundColor: const Color(0xFF2196F3),
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );

      debugPrint('✅ Restore purchases completed');
    } catch (e) {
      debugPrint('❌ Error restoring purchases: \$e');

      Get.snackbar(
        'Lỗi khôi phục',
        'Không thể khôi phục giao dịch. Vui lòng thử lại.',
        backgroundColor: const Color(0xFFF44336),
        colorText: Colors.white,
      );
    } finally {
      isRestoring.value = false;
    }
  }

  /// Start restore cooldown
  void _startRestoreCooldown() {
    isRestoreCooldown.value = true;
    _restoreCooldownTimer?.cancel();
    _restoreCooldownTimer = Timer(_restoreCooldown, () {
      isRestoreCooldown.value = false;
    });
  }

  /// Load premium status from SharedPreferences
  void _loadPremiumStatus() {
    try {
      final jsonString = _prefs.getString(_premiumKey);
      if (jsonString != null) {
        final json = jsonDecode(jsonString) as Map<String, dynamic>;
        _premiumStatus.value = PremiumStatus.fromJson(json);
        if (_isDebugMode) debugPrint('✅ Premium status loaded: \${_premiumStatus.value.statusText}');
      } else {
        if (_isDebugMode) debugPrint('ℹ️ No saved premium status found, using default');
      }
    } catch (e) {
      if (_isDebugMode) debugPrint('⚠️ Error loading premium status: \$e');
    }
  }

  /// Save premium status to SharedPreferences
  void _savePremiumStatus() {
    try {
      final jsonString = jsonEncode(_premiumStatus.value.toJson());
      _prefs.setString(_premiumKey, jsonString);
      if (_isDebugMode) debugPrint('💾 Premium status saved');
    } catch (e) {
      if (_isDebugMode) debugPrint('⚠️ Error saving premium status: \$e');
    }
  }

  /// Reset premium status to default (for testing)
  Future<void> resetPremiumStatusForTesting() async {
    try {
      await _prefs.remove(_premiumKey);
      _premiumStatus.value = PremiumStatus(); // Default constructor: 0 slots
      _lifetimeQuota = null;

      debugPrint('🔄 Premium status reset to default:');
      debugPrint('   - Total slots: \${_premiumStatus.value.totalSlots}');
      debugPrint('   - Status: \${_premiumStatus.value.statusText}');
    } catch (e) {
      debugPrint('❌ Error resetting premium status: \$e');
    }
  }
}
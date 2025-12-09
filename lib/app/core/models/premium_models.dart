import 'package:flutter/material.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

/// Enum cho các loại gói premium
enum PremiumPlanType {
  individual,
  family,
  extended,
  lifetime,
}

/// Extension cho PremiumPlanType để get Product ID
extension PremiumPlanTypeExtension on PremiumPlanType {
  /// Get Product ID từ Google Play / App Store
  String get productId {
    switch (this) {
      case PremiumPlanType.individual:
        return 'com.rvn.tuvivietnam.1laso';
      case PremiumPlanType.family:
        return 'com.rvn.tuvivietnam.5laso';
      case PremiumPlanType.extended:
        return 'com.rvn.tuvivietnam.10laso';
      case PremiumPlanType.lifetime:
        return 'com.rvn.tuvivietnam.vohanlaso';
    }
  }

  /// Get số lượng slot lá số từ plan type
  int get slotCount {
    switch (this) {
      case PremiumPlanType.individual:
        return 1;
      case PremiumPlanType.family:
        return 7; // Mua 5 tặng 2
      case PremiumPlanType.extended:
        return 15; // Mua 10 tặng 5
      case PremiumPlanType.lifetime:
        return -1; // -1 = unlimited
    }
  }
}

/// Model cho một gói premium
class PremiumPlan {
  final PremiumPlanType type;
  final String title;
  final String price;
  final String iconPath;
  final List<Color> gradientColors;
  final bool isPopular;
  final String duration;
  final double originalPrice;
  final double discountedPrice;
  final String? badge;
  final String? subtitle;
  final List<PremiumPlanDetailGroup> detailGroups;
  final List<String> features;

  /// ProductDetails từ store (null nếu chưa load hoặc store không available)
  ProductDetails? productDetails;

  PremiumPlan({
    required this.type,
    required this.title,
    required this.price,
    required this.iconPath,
    required this.gradientColors,
    this.isPopular = false,
    required this.duration,
    required this.originalPrice,
    required this.discountedPrice,
    this.badge,
    this.subtitle,
    required this.detailGroups,
    this.features = const [],
    this.productDetails,
  });

  /// Get Product ID cho plan này
  String get productId => type.productId;

  /// Get số slot lá số cho plan này
  int get slotCount => type.slotCount;

  /// Get giá từ store (nếu có), fallback về giá hardcode
  String get displayPrice {
    if (productDetails != null) {
      return productDetails!.price;
    }
    return price;
  }

  /// Copy with method để update productDetails
  PremiumPlan copyWith({
    ProductDetails? productDetails,
  }) {
    return PremiumPlan(
      type: type,
      title: title,
      price: price,
      iconPath: iconPath,
      gradientColors: gradientColors,
      isPopular: isPopular,
      duration: duration,
      originalPrice: originalPrice,
      discountedPrice: discountedPrice,
      badge: badge,
      subtitle: subtitle,
      detailGroups: detailGroups,
      features: features,
      productDetails: productDetails ?? this.productDetails,
    );
  }

  /// Lấy danh sách các gói premium mặc định
  static List<PremiumPlan> getDefaultPlans() {
    return [
      PremiumPlan(
        type: PremiumPlanType.individual,
        title: 'Gói Cá Nhân',
        subtitle: '',
        price: '79.000 Đ',
        iconPath: 'assets/images/goi1.png',
        gradientColors: [const Color(0xFF6BA0F4), const Color(0xFF2E5BFF)],
        isPopular: true,
        duration: '1 lá số',
        originalPrice: 79000,
        discountedPrice: 79000,
        badge: 'Phổ biến',
        features: [
          'Tạo lá số và luận giải chi tiết',
          'Luận giải trọn đời',
          'Tử vi đại vận 10 năm',
          'Tử vi tiểu vận trong năm',
        ],
        detailGroups: [
          PremiumPlanDetailGroup(
            title: '',
            items: [
              PremiumPlanDetailItem(
                content: 'Xem 1 lá số tử vi cá nhân.',
              ),
              PremiumPlanDetailItem(
                content: 'Phân tích tổng quan: mệnh, thân, sao chiếu, cục mệnh.',
              ),
              PremiumPlanDetailItem(
                content: '12 cung chi tiết (Mệnh, Quan Lộc, Tài Bạch, Phu Thê, Phúc Đức...).',
              ),
              PremiumPlanDetailItem(
                content: 'Luận giải tiểu vận & đại vận theo năm.',
              ),
              PremiumPlanDetailItem(
                content: 'Lời khuyên & xu hướng vận hạn riêng.',
              ),
            ],
          ),
        ],
      ),

      PremiumPlan(
        type: PremiumPlanType.family,
        title: 'Gói Cá Nhân',
        subtitle: 'Mua 5 tặng 2',
        price: '299.000 Đ',
        iconPath: 'assets/images/goi2.png',
        gradientColors: [const Color(0xFF9C27B0), const Color(0xFFE91E63)],
        duration: '7 lá số',
        originalPrice: 553000,
        discountedPrice: 299000,
        badge: 'Tiết kiệm 46%',
        features: [
          'Tạo lá số và luận giải chi tiết',
          'Luận giải trọn đời',
          'Tử vi đại vận 10 năm',
          'Tử vi tiểu vận trong năm',
        ],
        detailGroups: [
          PremiumPlanDetailGroup(
            title: '',
            items: [
              PremiumPlanDetailItem(
                content: '7 lá số cho gia đình hoặc bạn bè.',
              ),
              PremiumPlanDetailItem(
                content: 'Mỗi lá số có phân tích tổng quan, 12 cung, tiểu vận – đại vận, lời khuyên riêng.',
              ),
              PremiumPlanDetailItem(
                content: 'Lưu trữ vĩnh viễn, xem lại bất cứ lúc nào.',
              ),
              PremiumPlanDetailItem(
                content: 'Chỉ ~42.700₫/lá, tiết kiệm gần 50%.',
              ),
            ],
          ),
        ],
      ),

      PremiumPlan(
        type: PremiumPlanType.extended,
        title: 'Gói Mở Rộng',
        subtitle: 'Mua 10 tặng 5',
        price: '399.000 Đ',
        iconPath: 'assets/images/goi3.png',
        gradientColors: [const Color(0xFFFF9800), const Color(0xFFFF5722)],
        duration: '15 lá số',
        originalPrice: 1185000,
        discountedPrice: 399000,
        badge: 'Tiết kiệm 66%',
        features: [
          'Tạo lá số và luận giải chi tiết',
          'Luận giải trọn đời',
          'Tử vi đại vận 10 năm',
          'Tử vi tiểu vận trong năm',
        ],
        detailGroups: [
          PremiumPlanDetailGroup(
            title: '',
            items: [
              PremiumPlanDetailItem(
                content: '15 lá số cho bạn bè, đồng nghiệp, khách hàng.',
              ),
              PremiumPlanDetailItem(
                content: 'Mỗi lá số gồm tổng quan, 12 cung, tiểu vận – đại vận, lời khuyên, xu hướng theo năm.',
              ),
              PremiumPlanDetailItem(
                content: 'Lưu & chia sẻ vĩnh viễn.',
              ),
              PremiumPlanDetailItem(
                content: '~26.600₫/lá, tiết kiệm 65%.',
              ),
              PremiumPlanDetailItem(
                content: 'Phù hợp người yêu tử vi hoặc tư vấn phong thủy.',
              ),
            ],
          ),
        ],
      ),

      PremiumPlan(
        type: PremiumPlanType.lifetime,
        title: 'Gói Trọn Đời',
        subtitle: 'Xem trọn đời',
        price: '999.000 Đ',
        iconPath: 'assets/images/goi4.png',
        gradientColors: [const Color(0xFF9C27B0), const Color(0xFF673AB7)],
        duration: 'Không giới hạn',
        originalPrice: 999000,
        discountedPrice: 999000,
        badge: 'Tốt nhất',
        features: [
          'Tạo lá số và luận giải chi tiết',
          'Luận giải trọn đời',
          'Tử vi đại vận 10 năm',
          'Tử vi tiểu vận trong năm',
        ],
        detailGroups: [
          PremiumPlanDetailGroup(
            title: '',
            items: [
              PremiumPlanDetailItem(
                content: 'Xem không giới hạn lá số cho bản thân & người khác.',
              ),
              PremiumPlanDetailItem(
                content: 'Gồm phân tích tổng quan, 12 cung, tiểu vận – đại vận, lời khuyên & xu hướng từng năm, tử vi con cái.',
              ),
              PremiumPlanDetailItem(
                content: 'Cập nhật trọn đời miễn phí khi có tính năng mới.',
              ),
            ],
          ),
        ],
      ),
    ];
  }

  /// Tính phần trăm tiết kiệm
  double get savingsPercentage {
    if (originalPrice <= discountedPrice) return 0;
    return ((originalPrice - discountedPrice) / originalPrice * 100);
  }

  /// Kiểm tra có giảm giá không
  bool get hasDiscount => savingsPercentage > 0;

  /// Lấy text mô tả tiết kiệm
  String get savingsText {
    if (!hasDiscount) return '';
    return 'Tiết kiệm ${savingsPercentage.toInt()}%';
  }
}

class PremiumPlanDetailGroup {
  final String title;
  final List<PremiumPlanDetailItem> items;

  const PremiumPlanDetailGroup({
    required this.title,
    required this.items,
  });
}

class PremiumPlanDetailItem {
  final String content;
  final List<String> subItems;

  const PremiumPlanDetailItem({
    required this.content,
    this.subItems = const [],
  });
}

/// Model cho tính năng premium
class PremiumFeature {
  final String title;
  final String description;
  final IconData icon;
  final bool isIncluded;

  PremiumFeature({
    required this.title,
    required this.description,
    required this.icon,
    this.isIncluded = true,
  });

  /// Lấy danh sách tính năng premium mặc định
  static List<PremiumFeature> getDefaultFeatures() {
    return [
      PremiumFeature(
        title: 'Tạo lá số và luận giải chi tiết',
        description: 'Tạo lá số không giới hạn với luận giải đầy đủ',
        icon: Icons.auto_stories,
      ),
      PremiumFeature(
        title: 'Luận giải trọn đời',
        description: 'Xem vận mệnh cả cuộc đời từ sinh đến tử',
        icon: Icons.timeline,
      ),
      PremiumFeature(
        title: 'Tử vi đại vận 10 năm',
        description: 'Dự đoán vận mệnh 10 năm tới một cách chi tiết',
        icon: Icons.calendar_view_month,
      ),
      PremiumFeature(
        title: 'Tử vi tiểu vận trong năm',
        description: 'Xem vận mệnh từng tháng trong năm hiện tại',
        icon: Icons.calendar_today,
      ),
    ];
  }
}

/// Model cho trạng thái premium của user
/// ✅ SIMPLIFIED: Only totalSlots matters (source of truth)
class PremiumStatus {
  final bool isPremium;
  final PremiumPlanType? currentPlan;

  /// Tổng số slot lá số user có (source of truth)
  /// -1 = unlimited (lifetime)
  /// 0 = no slots
  /// > 0 = number of slots
  final int totalSlots;

  PremiumStatus({
    this.isPremium = false,
    this.currentPlan,
    this.totalSlots = 1, // Free user có 1 slot
  });

  /// Kiểm tra có phải tài khoản premium không
  bool get hasActivePremium => isPremium;

  /// Kiểm tra có phải lifetime không
  /// 🔥 CRITICAL FIX: Check totalSlots instead of currentPlan
  /// Because currentPlan can be null after restore from server
  bool get isLifetime => totalSlots == -1;

  /// Lấy text mô tả trạng thái
  String get statusText {
    if (!isPremium) return 'Tài khoản miễn phí';
    if (isLifetime) return 'Premium trọn đời (Không giới hạn)';
    return 'Premium ($totalSlots lá số)';
  }

  /// Convert to Map để lưu vào SharedPreferences
  Map<String, dynamic> toJson() {
    return {
      'isPremium': isPremium,
      'currentPlan': currentPlan?.toString(),
      'totalSlots': totalSlots,
    };
  }

  /// Create from Map
  factory PremiumStatus.fromJson(Map<String, dynamic> json) {
    PremiumPlanType? currentPlan;
    if (json['currentPlan'] != null) {
      currentPlan = PremiumPlanType.values.firstWhere(
        (plan) => plan.toString() == json['currentPlan'],
        orElse: () => PremiumPlanType.individual,
      );
    }

    return PremiumStatus(
      isPremium: json['isPremium'] ?? false,
      currentPlan: currentPlan,
      totalSlots: json['totalSlots'] ?? 1,
    );
  }

  /// Copy with method
  PremiumStatus copyWith({
    bool? isPremium,
    PremiumPlanType? currentPlan,
    int? totalSlots,
  }) {
    return PremiumStatus(
      isPremium: isPremium ?? this.isPremium,
      currentPlan: currentPlan ?? this.currentPlan,
      totalSlots: totalSlots ?? this.totalSlots,
    );
  }
}
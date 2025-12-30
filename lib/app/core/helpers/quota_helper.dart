import 'package:flutter/foundation.dart';

/// Helper class for encoding/decoding lifetime quota data into purchasedProducts array
/// Format: "_quota_{limit}_{used}_{resetDate}"
/// Example: "_quota_30_5_2025-12-15T00:00:00.000Z"
class QuotaHelper {
  static const String quotaPrefix = '_quota_';
  static const String separator = '_';

  /// Encode quota data to string format
  static String encode({
    required int limit,
    required int used,
    required DateTime resetAt,
  }) {
    final dateStr = resetAt.toUtc().toIso8601String();
    return '$quotaPrefix$limit$separator$used$separator$dateStr';
  }

  /// Decode quota data from string
  /// Returns null if invalid format or parsing fails
  static QuotaData? decode(String str) {
    try {
      if (!str.startsWith(quotaPrefix)) return null;

      final parts = str.split(separator);
      if (parts.length != 5) {
        debugPrint('⚠️ Invalid quota format: expected 5 parts, got ${parts.length}');
        return null;
      }

      final limit = int.tryParse(parts[2]);
      final used = int.tryParse(parts[3]);
      final resetAt = DateTime.tryParse(parts[4]);

      if (limit == null || used == null || resetAt == null) {
        debugPrint('⚠️ Failed to parse quota components: limit=$limit, used=$used, resetAt=$resetAt');
        return null;
      }

      return QuotaData(
        limit: limit,
        used: used,
        resetAt: resetAt,
      );

    } catch (e) {
      debugPrint('❌ Error decoding quota: $e');
      return null;
    }
  }

  /// Update quota in purchasedProducts array
  /// Preserves existing IAP product IDs, only replaces quota string
  static List<String> updateQuotaInProducts(
    List<dynamic>? currentProducts,
    QuotaData quota,
  ) {
    // Convert to List<String> and filter out non-strings
    final products = (currentProducts ?? [])
        .whereType<String>()
        .toList();

    // Remove old quota string (if exists)
    products.removeWhere((p) => p.startsWith(quotaPrefix));

    // Add new quota string
    products.add(encode(
      limit: quota.limit,
      used: quota.used,
      resetAt: quota.resetAt,
    ));

    return products;
  }

  /// Extract quota data from purchasedProducts array
  /// Returns null if no quota string found or parsing fails
  static QuotaData? extractFromProducts(List<dynamic>? products) {
    if (products == null || products.isEmpty) return null;

    try {
      final quotaString = products
          .whereType<String>()
          .firstWhere(
            (p) => p.startsWith(quotaPrefix),
            orElse: () => '',
          );

      if (quotaString.isEmpty) return null;

      return decode(quotaString);
    } catch (e) {
      debugPrint('⚠️ Error extracting quota from products: $e');
      return null;
    }
  }
}

/// Data class to hold quota information
class QuotaData {
  final int limit;
  final int used;
  final DateTime resetAt;

  QuotaData({
    required this.limit,
    required this.used,
    required this.resetAt,
  });

  bool get isExceeded => used >= limit;
  int get remaining => limit - used;

  /// Check if quota should be reset (resetAt date has passed)
  bool shouldReset() {
    return DateTime.now().isAfter(resetAt);
  }

  @override
  String toString() => 'QuotaData(limit: $limit, used: $used, remaining: $remaining, resetAt: $resetAt)';
}
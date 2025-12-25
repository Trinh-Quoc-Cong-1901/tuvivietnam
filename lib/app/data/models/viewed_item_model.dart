/// Model for viewed/saved items in the app
/// Model cho các item đã xem/lưu trong ứng dụng
class ViewedItem {
  final String id;
  final String title;
  final String type;
  final Map<String, dynamic> arguments;
  final DateTime createdAt;

  ViewedItem({
    required this.id,
    required this.title,
    required this.type,
    required this.arguments,
    required this.createdAt,
  });

  /// Convert to JSON for storage
  /// Chuyển đổi sang JSON để lưu trữ
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'type': type,
      'arguments': arguments,
      'createdAt': createdAt.millisecondsSinceEpoch,
    };
  }

  /// Create from JSON
  /// Tạo từ JSON
  factory ViewedItem.fromJson(Map<String, dynamic> json) {
    return ViewedItem(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      type: json['type'] ?? '',
      arguments: Map<String, dynamic>.from(json['arguments'] ?? {}),
      createdAt: DateTime.fromMillisecondsSinceEpoch(json['createdAt'] ?? 0),
    );
  }

  /// Create copy with updated values
  /// Tạo bản sao với giá trị được cập nhật
  ViewedItem copyWith({
    String? id,
    String? title,
    String? type,
    Map<String, dynamic>? arguments,
    DateTime? createdAt,
  }) {
    return ViewedItem(
      id: id ?? this.id,
      title: title ?? this.title,
      type: type ?? this.type,
      arguments: arguments ?? this.arguments,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ViewedItem && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'ViewedItem(id: $id, title: $title, type: $type, createdAt: $createdAt)';
  }
}
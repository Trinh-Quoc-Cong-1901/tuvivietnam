/// Birth hour model for Vietnamese astrology
/// Model giờ sinh trong tử vi Việt Nam
class BirthHour {
  final String name;
  final String timeRange;
  final String displayText;

  const BirthHour({
    required this.name,
    required this.timeRange,
    required this.displayText,
  });

  @override
  String toString() => displayText;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is BirthHour && other.name == name;
  }

  @override
  int get hashCode => name.hashCode;

  /// List of all Vietnamese birth hours
  /// Danh sách tất cả giờ sinh trong tử vi Việt Nam
  static const List<BirthHour> allHours = [
    BirthHour(
      name: 'Tý sớm',
      timeRange: '0h - 1h',
      displayText: 'Tý sớm (0h - 1h)',
    ),
    BirthHour(
      name: 'Sửu',
      timeRange: '1h - 3h',
      displayText: 'Sửu (1h - 3h)',
    ),
    BirthHour(
      name: 'Dần',
      timeRange: '3h - 5h',
      displayText: 'Dần (3h - 5h)',
    ),
    BirthHour(
      name: 'Mão',
      timeRange: '5h - 7h',
      displayText: 'Mão (5h - 7h)',
    ),
    BirthHour(
      name: 'Thìn',
      timeRange: '7h - 9h',
      displayText: 'Thìn (7h - 9h)',
    ),
    BirthHour(
      name: 'Tỵ',
      timeRange: '9h - 11h',
      displayText: 'Tỵ (9h - 11h)',
    ),
    BirthHour(
      name: 'Ngọ',
      timeRange: '11h - 13h',
      displayText: 'Ngọ (11h - 13h)',
    ),
    BirthHour(
      name: 'Mùi',
      timeRange: '13h - 15h',
      displayText: 'Mùi (13h - 15h)',
    ),
    BirthHour(
      name: 'Thân',
      timeRange: '15h - 17h',
      displayText: 'Thân (15h - 17h)',
    ),
    BirthHour(
      name: 'Dậu',
      timeRange: '17h - 19h',
      displayText: 'Dậu (17h - 19h)',
    ),
    BirthHour(
      name: 'Tuất',
      timeRange: '19h - 21h',
      displayText: 'Tuất (19h - 21h)',
    ),
    BirthHour(
      name: 'Hợi',
      timeRange: '21h - 23h',
      displayText: 'Hợi (21h - 23h)',
    ),
    BirthHour(
      name: 'Tý muộn',
      timeRange: '23h - 0h',
      displayText: 'Tý muộn (23h - 0h)',
    ),
  ];

  /// Find birth hour by name
  /// Tìm giờ sinh theo tên
  static BirthHour? findByName(String name) {
    try {
      return allHours.firstWhere((hour) => hour.name == name);
    } catch (e) {
      return null;
    }
  }
}
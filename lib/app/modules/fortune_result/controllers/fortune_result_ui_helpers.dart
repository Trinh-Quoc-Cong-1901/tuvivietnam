import 'package:flutter/material.dart';

mixin FortuneResultUIHelpers {
  String getWeekdayName(int weekday) {
    const days = [
      'Thứ 2',
      'Thứ 3',
      'Thứ 4',
      'Thứ 5',
      'Thứ 6',
      'Thứ 7',
      'Chủ nhật'
    ];
    return days[weekday - 1];
  }

  int getStartHourFromChi(String chi) {
    const chiToStartHour = {
      'Tý': 23,
      'Sửu': 1,
      'Dần': 3,
      'Mão': 5,
      'Thìn': 7,
      'Tỵ': 9,
      'Ngọ': 11,
      'Mùi': 13,
      'Thân': 15,
      'Dậu': 17,
      'Tuất': 19,
      'Hợi': 21
    };
    return chiToStartHour[chi] ?? 0;
  }

  String getScoreDescription(double score, {bool isWedding = false}) {
    if (isWedding) {
      if (score >= 80) return "Rất hợp";
      if (score >= 65) return "Hợp mệnh";
      if (score >= 50) return "Bình thường";
    } else {
      if (score >= 80) return "Rất Tốt";
      if (score >= 65) return "Tốt";
      if (score >= 50) return "Khá Tốt";
    }
    return "Nên Cân Nhắc";
  }

  Color getScoreColor(double score) {
    if (score < 39.5) {
      // Xấu range
      return const Color(0xFFF05D07);
    } else if (score < 59.5) {
      // Trung bình range
      return const Color(0xFFD2C106);
    } else {
      // Tốt range
      return const Color(0xFF03C438);
    }
  }

  IconData getScoreIcon(double score) {
    if (score >= 80) return Icons.star_rounded;
    if (score >= 65) return Icons.check_circle_outline_rounded;
    if (score >= 50) return Icons.circle_outlined;
    return Icons.warning_amber_rounded;
  }
}

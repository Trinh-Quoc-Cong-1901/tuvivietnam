import 'package:flutter/material.dart';

abstract class BasePersonInfo {
  final String solarBirthDate;
  final String lunarBirthDate;
  final int age;
  final String element;
  final String? name; // Optional name field

  BasePersonInfo({
    required this.solarBirthDate,
    required this.lunarBirthDate,
    required this.age,
    required this.element,
    this.name,
  });

  Map<String, dynamic> toJson();
  BasePersonInfo copyWith({int? age});
}

abstract class BaseSuggestedDayInfo {
  final DateTime date;
  final String solarDateString;
  final String lunarDateString;
  final double score;
  final List<String> goodHours;
  final String? scoreDescription;
  final Color? scoreColor;
  final IconData? scoreIcon;

  BaseSuggestedDayInfo({
    required this.date,
    required this.solarDateString,
    required this.lunarDateString,
    required this.score,
    required this.goodHours,
    this.scoreDescription,
    this.scoreColor,
    this.scoreIcon,
  });

  Map<String, dynamic> toJson();
}

abstract class BaseYearAnalysis {
  final int lunarYear;
  final String lunarYearCanChi;

  BaseYearAnalysis({
    required this.lunarYear,
    required this.lunarYearCanChi,
  });

  Map<String, dynamic> toJson();
  BasePersonInfo getPersonInfo();
  List<BaseSuggestedDayInfo> getSuggestedDays();
}

enum SortType {
  totalScoreDesc,
  dateAsc,
}

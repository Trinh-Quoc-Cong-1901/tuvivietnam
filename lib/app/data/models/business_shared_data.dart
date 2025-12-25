import 'package:flutter/material.dart';
import 'package:tu_vi_dau_so/app/modules/fortune_result/base/models/base_models.dart';

/// Business specific suggested day info
/// Thông tin ngày được đề xuất dành cho business
class SuggestedBusinessDayInfo extends BaseSuggestedDayInfo {
  final int totalTabooCount;

  SuggestedBusinessDayInfo({
    required super.date,
    required super.solarDateString,
    required super.lunarDateString,
    required super.score,
    required super.goodHours,
    required this.totalTabooCount,
    super.scoreDescription,
    super.scoreColor,
    super.scoreIcon,
  });

  @override
  Map<String, dynamic> toJson() {
    return {
      'date': date.millisecondsSinceEpoch,
      'solarDateString': solarDateString,
      'lunarDateString': lunarDateString,
      'score': score,
      'goodHours': goodHours,
      'totalTabooCount': totalTabooCount,
      'scoreDescription': scoreDescription,
      'scoreColor': scoreColor?.value.toUnsigned(32),
      'scoreIcon': scoreIcon?.codePoint,
    };
  }

  factory SuggestedBusinessDayInfo.fromJson(Map<String, dynamic> json) {
    return SuggestedBusinessDayInfo(
      date: DateTime.fromMillisecondsSinceEpoch(json['date'] ?? 0),
      solarDateString: json['solarDateString'] ?? '',
      lunarDateString: json['lunarDateString'] ?? '',
      score: (json['score'] ?? 0.0).toDouble(),
      goodHours: List<String>.from(json['goodHours'] ?? []),
      totalTabooCount: json['totalTabooCount'] ?? 0,
      scoreDescription: json['scoreDescription'],
      scoreColor: json['scoreColor'] != null ? Color(json['scoreColor']) : null,
      scoreIcon: json['scoreIcon'] != null ? IconData(json['scoreIcon'], fontFamily: 'MaterialIcons') : null,
    );
  }
}

/// Business specific person info
/// Thông tin người dùng dành cho business
class BusinessPersonInfo extends BasePersonInfo {
  BusinessPersonInfo({
    required super.solarBirthDate,
    required super.lunarBirthDate,
    required super.age,
    required super.element,
    super.name,
  });

  @override
  Map<String, dynamic> toJson() {
    return {
      'solarBirthDate': solarBirthDate,
      'lunarBirthDate': lunarBirthDate,
      'age': age,
      'element': element,
      'name': name,
    };
  }

  factory BusinessPersonInfo.fromJson(Map<String, dynamic> json) {
    return BusinessPersonInfo(
      solarBirthDate: json['solarBirthDate'] ?? '',
      lunarBirthDate: json['lunarBirthDate'] ?? '',
      age: json['age'] ?? 0,
      element: json['element'] ?? '',
      name: json['name'],
    );
  }

  @override
  BusinessPersonInfo copyWith({int? age}) {
    return BusinessPersonInfo(
      solarBirthDate: solarBirthDate,
      lunarBirthDate: lunarBirthDate,
      age: age ?? this.age,
      element: element,
      name: name,
    );
  }
}

/// Business specific year analysis
/// Phân tích năm dành cho business
class BusinessYearAnalysis extends BaseYearAnalysis {
  final BusinessPersonInfo personInfo;
  final List<SuggestedBusinessDayInfo> suggestedDays;

  BusinessYearAnalysis({
    required super.lunarYear,
    required super.lunarYearCanChi,
    required this.personInfo,
    required this.suggestedDays,
  });

  @override
  Map<String, dynamic> toJson() {
    return {
      'lunarYear': lunarYear,
      'lunarYearCanChi': lunarYearCanChi,
      'personInfo': personInfo.toJson(),
      'suggestedDays': suggestedDays.map((day) => day.toJson()).toList(),
    };
  }

  factory BusinessYearAnalysis.fromJson(Map<String, dynamic> json) {
    return BusinessYearAnalysis(
      lunarYear: json['lunarYear'] ?? 0,
      lunarYearCanChi: json['lunarYearCanChi'] ?? '',
      personInfo: BusinessPersonInfo.fromJson(Map<String, dynamic>.from(json['personInfo'] ?? {})),
      suggestedDays: (json['suggestedDays'] as List<dynamic>? ?? [])
          .map((day) => SuggestedBusinessDayInfo.fromJson(Map<String, dynamic>.from(day)))
          .toList(),
    );
  }

  @override
  BasePersonInfo getPersonInfo() => personInfo;

  @override
  List<BaseSuggestedDayInfo> getSuggestedDays() => suggestedDays;
}
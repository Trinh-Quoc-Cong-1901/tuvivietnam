import 'package:tu_vi_dau_so/app/modules/fortune_result/base/models/base_models.dart';

/// Viewer information for xem ngày tốt xấu feature
/// Thông tin người xem cho tính năng xem ngày tốt xấu
class ViewerInfo extends BasePersonInfo {
  ViewerInfo({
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

  factory ViewerInfo.fromJson(Map<String, dynamic> json) {
    return ViewerInfo(
      solarBirthDate: json['solarBirthDate'] ?? '',
      lunarBirthDate: json['lunarBirthDate'] ?? '',
      age: json['age'] ?? 0,
      element: json['element'] ?? '',
      name: json['name'],
    );
  }

  @override
  ViewerInfo copyWith({int? age}) {
    return ViewerInfo(
      solarBirthDate: solarBirthDate,
      lunarBirthDate: lunarBirthDate,
      age: age ?? this.age,
      element: element,
      name: name,
    );
  }
}
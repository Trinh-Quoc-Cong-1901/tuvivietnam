// lib/modules/fortune_result/widgets/result_person_info_card.dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ResultPersonInfoCard extends StatelessWidget {
  final String? title;
  final String? name;
  final String solarBirthDate;
  final String lunarBirthDate; // Định dạng "dd/MM/yyyy (Can Chi)"
  final int age;
  final String element; // Định dạng "Nạp Âm" ví dụ: "Bạch Lạp Kim"
  final String? gender; // Optional gender parameter
  final String? dateRangeString; // Optional date range for xuất hành

  const ResultPersonInfoCard({
    super.key,
    this.title,
    this.name,
    required this.solarBirthDate,
    required this.lunarBirthDate,
    required this.age,
    required this.element,
    this.gender,
    this.dateRangeString,
  });

  @override
  Widget build(BuildContext context) {
    // --- START: Logic tách chuỗi (Đã cập nhật) ---

    // Tách Mệnh chính và Nạp Âm chi tiết từ chuỗi `element`
    String mainElement = ''; // Ví dụ: "Kim"
    final elementParts = element.split(' ');
    if (elementParts.isNotEmpty) {
      // Lấy từ cuối cùng trong chuỗi
      mainElement = elementParts.last;
    }

    // Tách Ngày Âm Lịch và Can Chi từ chuỗi `lunarBirthDate`
    String lunarDateOnly = lunarBirthDate;
    String lunarCanChi = '';
    final canChiMatch = RegExp(r'\((.*?)\)').firstMatch(lunarBirthDate);
    if (canChiMatch != null) {
      lunarCanChi = canChiMatch.group(1) ?? '';
      lunarDateOnly = lunarBirthDate.split('(').first.trim();
    }

    // --- END: Logic tách chuỗi ---

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null)
          Text(
            title!,
            style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w600),
          ),
        SizedBox(height: 4.h),
        if (name != null) _buildInfoRow(label: 'Họ và tên:', value: name!),
        _buildInfoRow(
            label: 'Ngày sinh:',
            value: '$solarBirthDate tức ngày $lunarDateOnly âm lịch.'),
        if (gender != null) _buildInfoRow(label: 'Giới tính:', value: gender!),
        _buildInfoRow(
            label: 'Tuổi:',
            value: lunarCanChi,
            label2: 'mệnh:',
            // Hiển thị Mệnh chính và Nạp âm chi tiết trong ngoặc
            value2: '$mainElement ($element)'),
        _buildInfoRow(label: 'Tuổi âm:', value: '$age tuổi'),
        if (dateRangeString != null)
          _buildInfoRow(label: 'Thời gian xem:', value: dateRangeString!),
      ],
    );
  }

  /// Widget helper để hiển thị một dòng thông tin, hỗ trợ 1 hoặc 2 cặp label-value.
  Widget _buildInfoRow({
    required String label,
    required String value,
    String? label2,
    String? value2,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 2.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('🔸 ', style: TextStyle(fontSize: 18.sp, color: Colors.orange)),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: TextStyle(
                  fontSize: 18.sp,
                  color: Colors.black87,
                  height: 1.4,
                ),
                children: [
                  TextSpan(
                    text: '$label ',
                    style: TextStyle(
                        color: Colors.grey[800], fontWeight: FontWeight.bold),
                  ),
                  TextSpan(
                    text: value,
                    style: const TextStyle(fontWeight: FontWeight.normal),
                  ),
                  // Hiển thị phần thứ 2 nếu có
                  if (label2 != null && value2 != null)
                    TextSpan(
                      text: ', $label2 ',
                      style: TextStyle(color: Colors.grey[800]),
                    ),
                  if (label2 != null && value2 != null)
                    TextSpan(
                      text: value2,
                      style: const TextStyle(fontWeight: FontWeight.normal),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

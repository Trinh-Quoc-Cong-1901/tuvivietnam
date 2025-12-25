// lib/modules/fortune_result/widgets/feng_shui_analysis_card.dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class FengShuiAnalysisCard extends StatelessWidget {
  final String title;
  final String kimLauStatus;
  final String hoangOcStatus;
  final String tamTaiStatus;

  const FengShuiAnalysisCard({
    super.key,
    required this.title,
    required this.kimLauStatus,
    required this.hoangOcStatus,
    required this.tamTaiStatus,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: TextStyle(fontSize: 18.sp, height: 1.45)),
        SizedBox(height: 8.h),
        _buildAnalysisItem(kimLauStatus),
        _buildAnalysisItem(hoangOcStatus),
        _buildAnalysisItem(tamTaiStatus),
      ],
    );
  }

  Widget _buildAnalysisItem(String text) {
    final lowerText = text.toLowerCase();
    final bool isPham = (lowerText.contains("phạm") ||
            lowerText.contains("gặp") ||
            lowerText.contains("sát") ||
            lowerText.contains("tử")) &&
        !lowerText.contains("không phạm");

    return Row(
      children: [
        Text(
          '🔸 ',
          style: TextStyle(
            fontSize: 18.sp,
            color: Colors.orange,
          ),
        ),
        SizedBox(width: 8.w),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: isPham ? FontWeight.bold : FontWeight.normal,
              color: isPham ? Colors.red : Colors.black87,
              height: 1.45,
            ),
          ),
        ),
      ],
    );
  }
}

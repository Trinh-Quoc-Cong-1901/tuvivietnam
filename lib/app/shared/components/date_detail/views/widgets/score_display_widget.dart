import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Widget to display score information for dates
/// Widget hiển thị thông tin điểm số cho ngày
class ScoreDisplayWidget extends StatelessWidget {
  final Map<String, dynamic> score1;
  final Map<String, dynamic>? score2;
  final VoidCallback? onTap;

  const ScoreDisplayWidget({
    super.key,
    required this.score1,
    this.score2,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(8.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildScoreItem(score1),
            if (score2 != null) ...[
              SizedBox(height: 8.h),
              _buildScoreItem(score2!),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildScoreItem(Map<String, dynamic> scoreData) {
    final double score = scoreData['score'] ?? 0.0;
    final Color? color = scoreData['color'];
    final IconData? icon = scoreData['icon'];
    final String? description = scoreData['description'];

    return Column(
      children: [
        if (icon != null)
          Icon(
            icon,
            color: color ?? Colors.grey,
            size: 24.sp,
          ),
        SizedBox(height: 4.h),
        Text(
          score.toStringAsFixed(1),
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.bold,
            color: color ?? Colors.black,
          ),
        ),
        if (description != null)
          Text(
            description,
            style: TextStyle(
              fontSize: 10.sp,
              color: Colors.grey.shade600,
            ),
            textAlign: TextAlign.center,
          ),
      ],
    );
  }
}
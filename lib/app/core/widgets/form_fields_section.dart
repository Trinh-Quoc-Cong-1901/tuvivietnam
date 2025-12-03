import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Reusable scrollable form section with padding and column layout.
/// Note: This version does not use Expanded to avoid constraints issues.
class FormFieldsSection extends StatelessWidget {
  final List<Widget> children;

  const FormFieldsSection({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(24.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }
}
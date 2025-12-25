// lib/modules/fortune_result/widgets/result_sorter_widget.dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ResultSorterWidget<T> extends StatelessWidget {
  final T currentSortType;
  final List<DropdownMenuItem<T>> items;
  final Function(T?)? onChanged;

  const ResultSorterWidget({
    super.key,
    required this.currentSortType,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text("Sắp xếp theo:",
            style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w700)),
        DropdownButton<T>(
          value: currentSortType,
          items: items,
          onChanged: onChanged,
          dropdownColor: Color(0xFFF0F0F0),
        ),
      ],
    );
  }
}

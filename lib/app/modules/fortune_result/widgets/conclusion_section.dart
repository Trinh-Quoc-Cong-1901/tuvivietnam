import 'package:tu_vi_dau_so/app/core/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ConclusionSection extends StatelessWidget {
  final String title;
  final String content;

  const ConclusionSection({
    Key? key,
    required this.title,
    required this.content,
  }) : super(key: key);

  List<TextSpan> _parseContent(String content) {
    final List<TextSpan> spans = [];
    final RegExp redRegex = RegExp(r'\*\*(.*?)\*\*');
    final RegExp greenRegex = RegExp(r'\+\+(.*?)\+\+');

    // Combine both patterns and sort matches by position
    final List<RegExpMatch> allMatches = [];
    allMatches.addAll(redRegex.allMatches(content).map((m) => m));
    allMatches.addAll(greenRegex.allMatches(content).map((m) => m));
    allMatches.sort((a, b) => a.start.compareTo(b.start));

    int lastMatchEnd = 0;

    for (final match in allMatches) {
      // Add normal text before the match
      if (match.start > lastMatchEnd) {
        spans.add(TextSpan(
          text: content.substring(lastMatchEnd, match.start),
        ));
      }

      // Determine if it's a red or green match
      bool isRed = content.substring(match.start, match.start + 2) == '**';

      // Add highlighted text
      spans.add(TextSpan(
        text: match.group(1),
        style: TextStyle(
          color: isRed ? Colors.red : Colors.green,
          fontWeight: FontWeight.bold,
        ),
      ));

      lastMatchEnd = match.end;
    }

    // Add any remaining text after the last match
    if (lastMatchEnd < content.length) {
      spans.add(TextSpan(
        text: content.substring(lastMatchEnd),
      ));
    }

    return spans;
  }

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        style: TextStyle(fontSize: 18.sp, height: 1.45, color: AppColors.black),
        children: [
          TextSpan(
            text: '$title ',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          ..._parseContent(content),
        ],
      ),
    );
  }
}

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// AI Loading Widget with typewriter animation
/// Displays AI avatar with rotating loading messages for horoscope analysis
class AiLoadingWidget extends StatefulWidget {
  const AiLoadingWidget({super.key});

  @override
  State<AiLoadingWidget> createState() => _AiLoadingWidgetState();
}

class _AiLoadingWidgetState extends State<AiLoadingWidget> with SingleTickerProviderStateMixin {
  int _currentMessageIndex = 0;
  bool _isAnimating = true;
  String _displayedText = '';
  int _currentCharIndex = 0;
  Timer? _typewriterTimer;
  double _charOpacity = 0.0; // Opacity for fading character
  int _loopCount = 0; // Track number of loops (max 1 loop = 2 cycles total)

  final List<String> _loadingMessages = [
    'Đang quan sát lá số của bạn… xin chờ một chút nhé!',
    'Lá số này thật bí ẩn và thú vị… suy ngẫm thêm một chút nữa.',
    'Khoan nào… vận khí đang chuyển động, cần xem kỹ thêm.',
  ];

  @override
  void initState() {
    super.initState();
    _startTypewriterAnimation();
  }

  @override
  void dispose() {
    _typewriterTimer?.cancel();
    _isAnimating = false;
    super.dispose();
  }

  void _startTypewriterAnimation() {
    if (!mounted || !_isAnimating) return;

    final currentMessage = _loadingMessages[_currentMessageIndex];
    _currentCharIndex = 0;

    _typewriterTimer?.cancel();
    _typewriterTimer = Timer.periodic(const Duration(milliseconds: 50), (timer) {
      if (!mounted || !_isAnimating) {
        timer.cancel();
        return;
      }

      if (_currentCharIndex < currentMessage.length) {
        setState(() {
          _currentCharIndex++;
          _displayedText = currentMessage.substring(0, _currentCharIndex);
          _charOpacity = 0.0; // Reset opacity for new character
        });

        // Fade in the new character
        Future.delayed(const Duration(milliseconds: 10), () {
          if (mounted) {
            setState(() {
              _charOpacity = 1.0;
            });
          }
        });
      } else {
        // Finished typing current message
        timer.cancel();
        _onAnimationEnd();
      }
    });
  }

  void _onAnimationEnd() {
    if (!mounted || !_isAnimating) return;

    // If we've shown all messages, check if we should loop
    if (_currentMessageIndex >= _loadingMessages.length - 1) {
      // Loop tối đa 1 lần (2 cycles total: 3 messages x 2 = 6 messages)
      if (_loopCount < 1) {
        // Wait 2-3 seconds then restart from beginning
        Future.delayed(const Duration(milliseconds: 2500), () {
          if (!mounted || !_isAnimating) return;
          setState(() {
            _loopCount++;
            _currentMessageIndex = 0;
            _displayedText = '';
          });
          _startTypewriterAnimation();
        });
      } else {
        // After 1 loop, stay on last message and stop
        setState(() {
          _displayedText = _loadingMessages.last;
          _isAnimating = false;
        });
      }
      return;
    }

    // Move to next message after a brief pause
    Future.delayed(const Duration(milliseconds: 2000), () {
      if (!mounted || !_isAnimating) return;
      setState(() {
        _currentMessageIndex++;
        _displayedText = '';
      });
      _startTypewriterAnimation();
    });
  }

  // Build styled text with "Lão Đại" in bold and fade effect for last character
  Widget _buildStyledMessage(String message) {
    if (message.isEmpty) {
      return SizedBox(
        height: 18.sp * 1.5 * 3, // fontSize * lineHeight * maxLines
      );
    }

    // Split into completed text and last character
    final completedText = message.length > 1 ? message.substring(0, message.length - 1) : '';
    final lastChar = message.isNotEmpty ? message[message.length - 1] : '';

    return Container(
      height: 18.sp * 1.5 * 3, // Fixed height for 3 lines (no UI jump)
      alignment: Alignment.topCenter,
      child: RichText(
        textAlign: TextAlign.center,
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
        text: TextSpan(
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF212121),
            height: 1.5,
          ),
          children: _buildTextSpans(completedText, lastChar),
        ),
      ),
    );
  }

  // Build text spans with "Lão Đại" bold and last char with fade
  List<TextSpan> _buildTextSpans(String completedText, String lastChar) {
    final List<TextSpan> spans = [];

    // Process completed text (without last char) with "Lão Đại" bold
    if (completedText.isNotEmpty) {
      final parts = completedText.split('Lão Đại');
      for (int i = 0; i < parts.length; i++) {
        if (i > 0) {
          // Add "Lão Đại" in bold
          spans.add(
            const TextSpan(
              text: 'Lão Đại',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          );
        }
        if (parts[i].isNotEmpty) {
          spans.add(TextSpan(text: parts[i]));
        }
      }
    }

    // Add last character with fade effect
    if (lastChar.isNotEmpty) {
      // Check if current position is inside "Lão Đại" phrase
      final fullText = completedText + lastChar;
      bool needsBold = false;

      // Find all positions of "Lão Đại" in full text
      int pos = 0;
      while ((pos = fullText.indexOf('Lão Đại', pos)) != -1) {
        final endPos = pos + 'Lão Đại'.length;
        // Check if last char is within this "Lão Đại"
        if (fullText.length >= pos && fullText.length <= endPos) {
          needsBold = true;
          break;
        }
        pos++;
      }

      spans.add(
        TextSpan(
          text: lastChar,
          style: TextStyle(
            color: const Color(0xFF212121).withValues(alpha: _charOpacity),
            fontWeight: needsBold ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      );
    }

    return spans;
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 32.h, horizontal: 24.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            
            // Typewriter animation with bold "Lão Đại"
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: _buildStyledMessage(_displayedText),
            ),
          ],
        ),
      ),
    );
  }
}
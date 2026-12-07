import 'package:flutter/material.dart';

class AnimatedNumber extends StatelessWidget {
  final num value;
  final TextStyle? style;
  final Duration duration;

  const AnimatedNumber({
    super.key,
    required this.value,
    this.style,
    this.duration = const Duration(milliseconds: 700),
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<num>(
      tween: Tween<num>(begin: 0, end: value),
      duration: duration,
      builder: (context, val, child) {
        final text = val is double ? val.toStringAsFixed(1) : val.toString();
        return Text(text, style: style);
      },
    );
  }
}

import 'package:flutter/material.dart';

class GradientFader extends StatelessWidget {
  final Alignment begin;
  final Alignment end;

  const GradientFader.bottom({super.key})
    : begin = Alignment.topCenter,
      end = Alignment.bottomCenter;
  const GradientFader.top({super.key})
    : begin = Alignment.bottomCenter,
      end = Alignment.topCenter;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Positioned.fill(
      child: IgnorePointer(
        // Пропускает тапы сквозь себя на контент сзади
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: begin,
              end: end,
              colors: [
                theme.scaffoldBackgroundColor.withValues(alpha: 0.0),
                theme.scaffoldBackgroundColor.withValues(alpha: 0.8),
                theme.scaffoldBackgroundColor,
              ],
              stops: const [0.0, 0.45, 1.0],
            ),
          ),
        ),
      ),
    );
  }
}

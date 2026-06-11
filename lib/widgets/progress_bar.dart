import 'package:flutter/material.dart';

class ProgressBar extends StatelessWidget {
  final double progress;
  final String label;

  const ProgressBar({
    super.key,
    required this.progress,
    this.label = '',
  });

  @override
  Widget build(BuildContext context) {
    final clampedProgress = progress.clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label.isNotEmpty) Text(label),
        LinearProgressIndicator(value: clampedProgress),
        const SizedBox(height: 12),
      ],
    );
  }
}

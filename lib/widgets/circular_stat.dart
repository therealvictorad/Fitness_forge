import 'package:flutter/material.dart';
import '../theme/app_text.dart';

class CircularStat extends StatelessWidget {
  final String label;
  final double value;
  final double goal;
  final String unit;
  final Color color;
  final double size;

  const CircularStat({
    super.key,
    required this.label,
    required this.value,
    required this.goal,
    required this.unit,
    required this.color,
    this.size = 100,
  });

  @override
  Widget build(BuildContext context) {
    final progress = (value / goal).clamp(0.0, 1.0);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Subhead label
        Text(
          label.toUpperCase(),
          style: AppText.statLabel.copyWith(
            color: Colors.white70,
            fontWeight: FontWeight.bold, // make it bold
            fontSize: 11, // slightly bigger
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: 110, // bigger circle
          height: 110,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Background circle
              CircularProgressIndicator(
                value: 1,
                strokeWidth: 6,
                valueColor: AlwaysStoppedAnimation(Colors.white12),
              ),
              // Foreground progress
              CircularProgressIndicator(
                value: progress,
                strokeWidth: 6,
                color: color,
              ),
              // Center text
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "${value.toInt()}/${goal.toInt()}",
                    style: AppText.statValue.copyWith(
                      fontSize: size * 0.12, // reduce if too big
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';

const List<String> dimensionLabels = [
  'Entertainment',
  'Education',
  'Lifestyle',
  'Tech',
  'Music',
];

const List<Color> dimensionColors = [
  Color(0xFFFF0050),
  Color(0xFF00F2EA),
  Color(0xFFFFB800),
  Color(0xFF7B61FF),
  Color(0xFF00C853),
];

class VectorBars extends StatelessWidget {
  final List<double> vector;
  final bool showLabels;
  final double barHeight;
  final bool compact;

  const VectorBars({
    super.key,
    required this.vector,
    this.showLabels = false,
    this.barHeight = 8,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: List.generate(vector.length, (index) {
        return Padding(
          padding: EdgeInsets.only(bottom: compact ? 4 : 8),
          child: Row(
            children: [
              if (showLabels)
                SizedBox(
                  width: compact ? 72 : 96,
                  child: Text(
                    dimensionLabels[index],
                    style: TextStyle(
                      fontSize: compact ? 10 : 12,
                      color: Colors.white70,
                    ),
                  ),
                ),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: vector[index].clamp(0.0, 1.0),
                    minHeight: barHeight,
                    backgroundColor: Colors.white12,
                    valueColor: AlwaysStoppedAnimation(dimensionColors[index]),
                  ),
                ),
              ),
              if (!showLabels) ...[
                const SizedBox(width: 8),
                SizedBox(
                  width: 36,
                  child: Text(
                    vector[index].toStringAsFixed(2),
                    style: const TextStyle(
                      fontSize: 11,
                      color: Colors.white54,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ] else ...[
                const SizedBox(width: 8),
                Text(
                  vector[index].toStringAsFixed(2),
                  style: const TextStyle(
                    fontSize: 11,
                    color: Colors.white54,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ],
          ),
        );
      }),
    );
  }
}

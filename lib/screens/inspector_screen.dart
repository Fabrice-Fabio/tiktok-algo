import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import '../widgets/vector_bars.dart';

class InspectorScreen extends StatelessWidget {
  const InspectorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final ranked = appState.ranked;
    final topVideoId = ranked.isNotEmpty ? ranked.first.video.id : null;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'User Vector',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 8),
        Card(
          color: const Color(0xFF1A1A2E),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: VectorBars(
              vector: appState.user.vector,
              showLabels: true,
              barHeight: 12,
            ),
          ),
        ),
        const SizedBox(height: 24),
        const Text(
          'Video Similarity Scores',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Green highlight = next recommended video (nearest neighbor)',
          style: TextStyle(color: Colors.white54, fontSize: 12),
        ),
        const SizedBox(height: 12),
        ...ranked.map((item) {
          final isTop = item.video.id == topVideoId;
          final scorePercent = (item.score * 100).round();

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            color: isTop
                ? const Color(0xFF0D3320)
                : const Color(0xFF1A1A2E),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(
                color: isTop
                    ? const Color(0xFF00C853)
                    : Colors.transparent,
                width: 2,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(item.video.emoji,
                          style: const TextStyle(fontSize: 28)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.video.title,
                              style: TextStyle(
                                color: isTop ? Colors.white : Colors.white70,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              item.video.category,
                              style: const TextStyle(
                                color: Colors.white54,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (isTop)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF00C853),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            'NEXT',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Text(
                        'Cosine similarity: ',
                        style: TextStyle(
                          color: Colors.white54,
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        '$scorePercent%',
                        style: TextStyle(
                          color: isTop
                              ? const Color(0xFF00C853)
                              : Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: item.score,
                      minHeight: 8,
                      backgroundColor: Colors.white12,
                      valueColor: AlwaysStoppedAnimation(
                        isTop
                            ? const Color(0xFF00C853)
                            : const Color(0xFFFF0050),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  VectorBars(
                    vector: item.video.vector,
                    showLabels: true,
                    compact: true,
                    barHeight: 6,
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}

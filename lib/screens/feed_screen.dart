import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/pool_result.dart';
import '../models/user.dart';
import '../state/app_state.dart';
import '../widgets/vector_bars.dart';

class FeedScreen extends StatelessWidget {
  const FeedScreen({super.key});

  String _formatDuration(int seconds) {
    if (seconds < 60) return '${seconds}s';
    final minutes = seconds ~/ 60;
    final remaining = seconds % 60;
    return remaining == 0 ? '${minutes}m' : '${minutes}m ${remaining}s';
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();

    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            itemCount: appState.ranked.length,
            itemBuilder: (context, index) {
              final ranked = appState.ranked[index];
              return AnimatedSwitcher(
                duration: const Duration(milliseconds: 400),
                switchInCurve: Curves.easeOut,
                child: _VideoCard(
                  key: ValueKey('${ranked.video.id}-$index'),
                  ranked: ranked,
                  rank: index + 1,
                  formatDuration: _formatDuration,
                  onAction: (action) =>
                      appState.interact(ranked.video, action),
                ),
              );
            },
          ),
        ),
        _UserVectorPanel(
          vector: appState.user.vector,
          interactionCount: appState.interactionCount,
          onReset: appState.resetUser,
        ),
      ],
    );
  }
}

class _VideoCard extends StatelessWidget {
  final RankedVideo ranked;
  final int rank;
  final String Function(int) formatDuration;
  final void Function(UserAction action) onAction;

  const _VideoCard({
    super.key,
    required this.ranked,
    required this.rank,
    required this.formatDuration,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final video = ranked.video;
    final scorePercent = (ranked.score * 100).round();

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: const Color(0xFF1A1A2E),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(video.emoji, style: const TextStyle(fontSize: 36)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        video.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${video.category} · ${formatDuration(video.durationSeconds)}',
                        style: const TextStyle(
                          color: Colors.white54,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  children: [
                    Text(
                      '#$rank',
                      style: const TextStyle(
                        color: Colors.white38,
                        fontSize: 11,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF0050).withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: const Color(0xFFFF0050).withValues(alpha: 0.5),
                        ),
                      ),
                      child: Text(
                        '$scorePercent% match',
                        style: const TextStyle(
                          color: Color(0xFFFF0050),
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _ActionButton(
                  label: 'Watch',
                  icon: Icons.play_arrow,
                  color: const Color(0xFF00C853),
                  onPressed: () => onAction(UserAction.watch),
                ),
                _ActionButton(
                  label: 'Replay',
                  icon: Icons.replay,
                  color: const Color(0xFF00F2EA),
                  onPressed: () => onAction(UserAction.replay),
                ),
                _ActionButton(
                  label: 'Like',
                  icon: Icons.favorite,
                  color: const Color(0xFFFF0050),
                  onPressed: () => onAction(UserAction.like),
                ),
                _ActionButton(
                  label: 'Skip',
                  icon: Icons.skip_next,
                  color: Colors.white54,
                  onPressed: () => onAction(UserAction.skip),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onPressed;

  const _ActionButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 16, color: color),
      label: Text(label, style: TextStyle(color: color, fontSize: 12)),
      style: OutlinedButton.styleFrom(
        side: BorderSide(color: color.withValues(alpha: 0.4)),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    );
  }
}

class _UserVectorPanel extends StatelessWidget {
  final List<double> vector;
  final int interactionCount;
  final VoidCallback onReset;

  const _UserVectorPanel({
    required this.vector,
    required this.interactionCount,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: const BoxDecoration(
        color: Color(0xFF12121F),
        border: Border(top: BorderSide(color: Colors.white12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'User vector · $interactionCount interactions',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
              TextButton(
                onPressed: onReset,
                style: TextButton.styleFrom(
                  foregroundColor: Colors.white54,
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text('Reset', style: TextStyle(fontSize: 12)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          VectorBars(vector: vector, barHeight: 10),
        ],
      ),
    );
  }
}

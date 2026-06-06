import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/pool_result.dart';
import '../models/video.dart';
import '../state/app_state.dart';

class TieredScreen extends StatefulWidget {
  const TieredScreen({super.key});

  @override
  State<TieredScreen> createState() => _TieredScreenState();
}

class _TieredScreenState extends State<TieredScreen> {
  static const _poolSizes = [200, 2000, 20000];

  Video? _selectedVideo;
  double _threshold = 0.5;
  bool _simulating = false;
  List<_PoolStep> _poolSteps = [];
  String? _finalMessage;
  bool _showBoostNote = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final videos = context.read<AppState>().videos;
      if (videos.isNotEmpty) {
        setState(() => _selectedVideo = videos.first);
      }
    });
  }

  Future<void> _launchSimulation() async {
    if (_selectedVideo == null || _simulating) return;

    final appState = context.read<AppState>();
    final boost = appState.interactionScoreFor(_selectedVideo!.id);

    setState(() {
      _simulating = true;
      _poolSteps = [];
      _finalMessage = null;
      _showBoostNote = boost > 0;
    });

    var stoppedAtPool = 0;

    for (var i = 0; i < _poolSizes.length; i++) {
      final poolSize = _poolSizes[i];
      final poolIndex = i + 1;

      setState(() {
        _poolSteps.add(_PoolStep(poolSize: poolSize, status: _StepStatus.running));
      });

      await Future.delayed(const Duration(milliseconds: 800));

      final result = appState.engine.simulatePool(
        _selectedVideo!,
        poolSize,
        _threshold,
        boost,
      );

      if (!mounted) return;

      setState(() {
        _poolSteps[i] = _PoolStep(
          poolSize: poolSize,
          status: result.passed ? _StepStatus.passed : _StepStatus.failed,
          result: result,
        );
      });

      await Future.delayed(const Duration(milliseconds: 1500));

      if (!result.passed) {
        stoppedAtPool = poolIndex;
        break;
      }
    }

    if (!mounted) return;

    setState(() {
      _simulating = false;
      if (stoppedAtPool == 0 && _poolSteps.every((s) => s.status == _StepStatus.passed)) {
        _finalMessage = 'Video went viral 🚀';
      } else if (stoppedAtPool > 0) {
        _finalMessage = 'Distribution stopped at pool $stoppedAtPool';
      } else {
        _finalMessage = 'Video went viral 🚀';
      }
    });
  }

  String _poolLabel(int poolSize) {
    if (poolSize >= 20000) return 'Pool 3: 20,000 people';
    if (poolSize >= 2000) return 'Pool 2: 2,000 people';
    return 'Pool 1: 200 people';
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final videos = appState.videos;
    final selected = _selectedVideo ?? (videos.isNotEmpty ? videos.first : null);
    final boost = selected != null
        ? appState.interactionScoreFor(selected.id)
        : 0.0;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Tiered Testing Simulation',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'How a video propagates through TikTok\'s distribution pools',
          style: TextStyle(color: Colors.white54, fontSize: 13),
        ),
        const SizedBox(height: 20),
        DropdownButton<Video>(
          value: selected,
          isExpanded: true,
          dropdownColor: const Color(0xFF1A1A2E),
          underline: Container(
            height: 1,
            color: Colors.white24,
          ),
          hint: const Text('Select video to test'),
          items: videos.map((video) {
            final score = appState.interactionScoreFor(video.id);
            final boosted = score > 0;
            return DropdownMenuItem(
              value: video,
              child: Row(
                children: [
                  Text(video.emoji),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      video.title,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  if (boosted) ...[
                    const SizedBox(width: 4),
                    const Text('🔥', style: TextStyle(fontSize: 14)),
                  ],
                ],
              ),
            );
          }).toList(),
          onChanged: _simulating
              ? null
              : (video) => setState(() {
                    _selectedVideo = video;
                    _poolSteps = [];
                    _finalMessage = null;
                  }),
        ),
        if (boost > 0) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFFF0050).withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: const Color(0xFFFF0050).withValues(alpha: 0.4),
              ),
            ),
            child: Row(
              children: [
                const Text('🔥', style: TextStyle(fontSize: 20)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Screen 1 boost active: ${boost.toStringAsFixed(1)} engagement signal',
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 20),
        Row(
          children: [
            const Text(
              'Engagement threshold',
              style: TextStyle(color: Colors.white70, fontSize: 13),
            ),
            const Spacer(),
            Text(
              _threshold.toStringAsFixed(2),
              style: const TextStyle(
                color: Color(0xFF00F2EA),
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        Slider(
          value: _threshold,
          min: 0.1,
          max: 0.9,
          divisions: 16,
          activeColor: const Color(0xFF00F2EA),
          inactiveColor: Colors.white24,
          onChanged: _simulating
              ? null
              : (value) => setState(() => _threshold = value),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: _simulating || selected == null ? null : _launchSimulation,
            icon: _simulating
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.rocket_launch),
            label: Text(_simulating ? 'Simulating...' : 'Launch simulation'),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFFF0050),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),
        ..._poolSteps.map((step) => _PoolCard(
              step: step,
              label: _poolLabel(step.poolSize),
            )),
        if (_poolSteps.length == _poolSizes.length &&
            _poolSteps.every((s) => s.status == _StepStatus.passed))
          _ViralPoolCard(visible: !_simulating && _finalMessage != null),
        if (_finalMessage != null) ...[
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _finalMessage!.contains('viral')
                  ? const Color(0xFF0D3320)
                  : const Color(0xFF2E1A1A),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _finalMessage!.contains('viral')
                    ? const Color(0xFF00C853)
                    : const Color(0xFFFF5252),
              ),
            ),
            child: Text(
              _finalMessage!,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _finalMessage!.contains('viral')
                    ? const Color(0xFF00C853)
                    : const Color(0xFFFF5252),
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ],
        if (_showBoostNote && _finalMessage != null) ...[
          const SizedBox(height: 12),
          const Text(
            'Note: Screen 1 interactions boosted this video\'s base engagement in the simulation.',
            style: TextStyle(color: Colors.white54, fontSize: 12),
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }
}

enum _StepStatus { running, passed, failed }

class _PoolStep {
  final int poolSize;
  final _StepStatus status;
  final PoolResult? result;

  _PoolStep({
    required this.poolSize,
    required this.status,
    this.result,
  });
}

class _PoolCard extends StatelessWidget {
  final _PoolStep step;
  final String label;

  const _PoolCard({required this.step, required this.label});

  @override
  Widget build(BuildContext context) {
    final result = step.result;
    final isRunning = step.status == _StepStatus.running;
    final passed = step.status == _StepStatus.passed;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isRunning
              ? Colors.white24
              : passed
                  ? const Color(0xFF00C853)
                  : const Color(0xFFFF5252),
          width: isRunning ? 1 : 2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              if (isRunning)
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              else
                Text(
                  passed ? '✅ Passed' : '❌ Stopped',
                  style: TextStyle(
                    color: passed
                        ? const Color(0xFF00C853)
                        : const Color(0xFFFF5252),
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
            ],
          ),
          if (result != null) ...[
            const SizedBox(height: 12),
            _MetricRow(
              label: 'Watch time rate',
              value: '${(result.watchTimeRate * 100).toStringAsFixed(1)}%',
            ),
            _MetricRow(
              label: 'Completion rate',
              value: '${(result.completionRate * 100).toStringAsFixed(1)}%',
            ),
            _MetricRow(
              label: 'Threshold',
              value: '${(result.threshold * 100).toStringAsFixed(0)}%',
            ),
            if (result.boostedByInteraction)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text(
                  '🔥 Boosted by Screen 1 interactions',
                  style: TextStyle(color: Color(0xFFFF0050), fontSize: 11),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _ViralPoolCard extends StatelessWidget {
  final bool visible;

  const _ViralPoolCard({required this.visible});

  @override
  Widget build(BuildContext context) {
    if (!visible) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFF0050), Color(0xFF7B61FF)],
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Row(
        children: [
          Text('🚀', style: TextStyle(fontSize: 32)),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'Pool 4: VIRAL — Full distribution unlocked',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricRow extends StatelessWidget {
  final String label;
  final String value;

  const _MetricRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.white54, fontSize: 12)),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w500,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

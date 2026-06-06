import 'video.dart';

class RankedVideo {
  final Video video;
  final double score;

  const RankedVideo({required this.video, required this.score});
}

class PoolResult {
  final int poolSize;
  final double watchTimeRate;
  final double completionRate;
  final double threshold;
  final bool passed;
  final bool boostedByInteraction;

  const PoolResult({
    required this.poolSize,
    required this.watchTimeRate,
    required this.completionRate,
    required this.threshold,
    required this.passed,
    required this.boostedByInteraction,
  });
}

import 'dart:math';

import '../models/pool_result.dart';
import '../models/user.dart';
import '../models/video.dart';

class RecommendationEngine {
  static const double learningRate = 0.1;

  double cosineSimilarity(List<double> a, List<double> b) {
    double dotProduct = 0;
    double magnitudeA = 0;
    double magnitudeB = 0;

    for (int i = 0; i < a.length; i++) {
      dotProduct += a[i] * b[i];
      magnitudeA += a[i] * a[i];
      magnitudeB += b[i] * b[i];
    }

    if (magnitudeA == 0 || magnitudeB == 0) return 0;
    return dotProduct / (sqrt(magnitudeA) * sqrt(magnitudeB));
  }

  double signalForAction(UserAction action) {
    switch (action) {
      case UserAction.watch:
        return 0.8;
      case UserAction.replay:
        return 1.0;
      case UserAction.like:
        return 0.4;
      case UserAction.skip:
        return -0.3;
    }
  }

  void updateUserVector(User user, Video video, UserAction action) {
    final signal = signalForAction(action);

    for (int i = 0; i < user.vector.length; i++) {
      user.vector[i] +=
          learningRate * signal * (video.vector[i] - user.vector[i]);
      user.vector[i] = user.vector[i].clamp(0.0, 1.0);
    }
  }

  List<RankedVideo> rankVideos(User user, List<Video> videos) {
    final ranked = videos
        .map(
          (video) => RankedVideo(
            video: video,
            score: cosineSimilarity(user.vector, video.vector),
          ),
        )
        .toList()
      ..sort((a, b) => b.score.compareTo(a.score));

    return ranked;
  }

  PoolResult simulatePool(
    Video video,
    int poolSize,
    double threshold,
    double interactionBoost, {
    Random? random,
  }) {
    final rng = random ?? Random();

    final baseEngagement =
        video.vector.reduce((a, b) => a + b) / video.vector.length;
    final normalizedBoost = (interactionBoost / 2.0) * 0.2;

    var watchTimeRate =
        baseEngagement + normalizedBoost + (rng.nextDouble() * 0.3 - 0.15);
    var completionRate =
        watchTimeRate * (0.7 + rng.nextDouble() * 0.3);

    watchTimeRate = watchTimeRate.clamp(0.0, 1.0);
    completionRate = completionRate.clamp(0.0, 1.0);

    final passed = watchTimeRate >= threshold;

    return PoolResult(
      poolSize: poolSize,
      watchTimeRate: watchTimeRate,
      completionRate: completionRate,
      threshold: threshold,
      passed: passed,
      boostedByInteraction: normalizedBoost > 0,
    );
  }
}

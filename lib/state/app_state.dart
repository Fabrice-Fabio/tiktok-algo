import 'package:flutter/foundation.dart';

import '../engine/recommendation_engine.dart';
import '../models/pool_result.dart';
import '../models/user.dart';
import '../models/video.dart';

class AppState extends ChangeNotifier {
  final RecommendationEngine _engine = RecommendationEngine();

  User _user = User();
  final List<Video> _videos = List.from(seedVideos);
  List<RankedVideo> _ranked = [];
  final Map<String, double> _videoInteractionScores = {};

  User get user => _user;
  List<RankedVideo> get ranked => _ranked;
  List<Video> get videos => _videos;
  RecommendationEngine get engine => _engine;
  int get interactionCount => _user.history.length;

  AppState() {
    _ranked = _engine.rankVideos(_user, _videos);
  }

  double interactionScoreFor(String videoId) {
    return (_videoInteractionScores[videoId] ?? 0.0).clamp(0.0, 2.0);
  }

  void interact(Video video, UserAction action) {
    final signal = _engine.signalForAction(action);
    _videoInteractionScores[video.id] =
        (_videoInteractionScores[video.id] ?? 0.0) + signal;

    _engine.updateUserVector(_user, video, action);
    _user.history.add(
      Interaction(videoId: video.id, action: action),
    );
    _ranked = _engine.rankVideos(_user, _videos);
    notifyListeners();
  }

  void resetUser() {
    _user = User();
    _videoInteractionScores.clear();
    _ranked = _engine.rankVideos(_user, _videos);
    notifyListeners();
  }
}

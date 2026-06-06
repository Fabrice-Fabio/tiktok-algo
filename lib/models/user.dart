enum UserAction { watch, replay, like, skip }

class Interaction {
  final String videoId;
  final UserAction action;
  final DateTime timestamp;

  Interaction({
    required this.videoId,
    required this.action,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();
}

class User {
  List<double> vector;
  List<Interaction> history;

  User({List<double>? vector})
      : vector = vector ?? [0.5, 0.5, 0.5, 0.5, 0.5],
        history = [];
}

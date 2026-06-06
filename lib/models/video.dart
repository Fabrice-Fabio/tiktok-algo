class Video {
  final String id;
  final String title;
  final String category;
  final String emoji;
  final int durationSeconds;
  final List<double> vector;

  const Video({
    required this.id,
    required this.title,
    required this.category,
    required this.emoji,
    required this.durationSeconds,
    required this.vector,
  });
}

final List<Video> seedVideos = [
  Video(
    id: '1',
    title: 'Insane dance challenge 🕺',
    category: 'Entertainment',
    emoji: '🕺',
    durationSeconds: 30,
    vector: [0.9, 0.0, 0.3, 0.1, 0.7],
  ),
  Video(
    id: '2',
    title: 'How to build a REST API',
    category: 'Tech',
    emoji: '💻',
    durationSeconds: 120,
    vector: [0.1, 0.8, 0.2, 0.9, 0.0],
  ),
  Video(
    id: '3',
    title: 'Easy pasta recipe',
    category: 'Lifestyle',
    emoji: '🍝',
    durationSeconds: 60,
    vector: [0.2, 0.5, 0.9, 0.1, 0.1],
  ),
  Video(
    id: '4',
    title: 'Flutter tutorial for beginners',
    category: 'Tech',
    emoji: '📱',
    durationSeconds: 180,
    vector: [0.1, 0.9, 0.1, 0.95, 0.0],
  ),
  Video(
    id: '5',
    title: 'Lo-fi beats to code to',
    category: 'Music',
    emoji: '🎵',
    durationSeconds: 45,
    vector: [0.4, 0.2, 0.3, 0.5, 0.9],
  ),
  Video(
    id: '6',
    title: 'Morning workout routine',
    category: 'Lifestyle',
    emoji: '💪',
    durationSeconds: 90,
    vector: [0.3, 0.4, 0.95, 0.1, 0.2],
  ),
  Video(
    id: '7',
    title: 'Comedian does impressions',
    category: 'Entertainment',
    emoji: '😂',
    durationSeconds: 25,
    vector: [0.95, 0.0, 0.1, 0.0, 0.3],
  ),
  Video(
    id: '8',
    title: 'Explain neural networks simply',
    category: 'Education',
    emoji: '🧠',
    durationSeconds: 150,
    vector: [0.1, 0.95, 0.0, 0.8, 0.1],
  ),
];

class Achievement {
  const Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.target,
    required this.progress,
    required this.isStreak,
  });
  final String id;
  final String title;
  final String description;
  final int target;
  final int progress;
  final bool isStreak;
  bool get unlocked => progress >= target;
  double get fraction => (progress / target).clamp(0.0, 1.0).toDouble();

  static List<Achievement> evaluate({
    required int completions,
    required int bestStreak,
  }) => [
        for (final milestone in [1, 10, 50, 100, 365])
          Achievement(
            id: 'completion_$milestone',
            title: milestone == 1 ? 'First step' : '$milestone steps forward',
            description: 'Record $milestone habit completions.',
            target: milestone,
            progress: completions,
            isStreak: false,
          ),
        for (final milestone in [3, 7, 14, 30, 100])
          Achievement(
            id: 'streak_$milestone',
            title: '$milestone-day rhythm',
            description: 'Complete a habit on $milestone consecutive scheduled days.',
            target: milestone,
            progress: bestStreak,
            isStreak: true,
          ),
      ];
}

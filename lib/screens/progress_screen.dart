import 'package:flutter/material.dart';
import '../data/learning_data.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/gradient_widgets.dart';

class ProgressScreen extends StatelessWidget {
  final AppState appState;

  const ProgressScreen({super.key, required this.appState});

  @override
  Widget build(BuildContext context) {
    final totalLessons = LearningData.lessons.length;
    final completedLessons = LearningData.lessons
        .where((l) => appState.completedLessonIds.contains(l.id))
        .toList();
    final totalWords = LearningData.allVocabulary.length;
    final masteredWords = appState.masteredWordIds.length;
    final quizProgress = appState.lastQuizTotal == 0
        ? 0.0
        : (appState.lastQuizScore / appState.lastQuizTotal).clamp(0.0, 1.0);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Progress',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Learning Progress & Daily Streak Banner
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: AppTheme.triColorGradient,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Level ${appState.level}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.local_fire_department_rounded,
                            color: Colors.white,
                            size: 18,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${appState.streakDays}-Day Streak',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '${appState.xp} Total XP',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 14),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: appState.levelProgress,
                    minHeight: 10,
                    color: Colors.white,
                    backgroundColor: Colors.white.withValues(alpha: 0.25),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          _ProgressTile(
            title: 'Daily Goal',
            subtitle:
                '${appState.minutesCompletedToday} of ${appState.dailyGoalMinutes} minutes',
            progress: appState.dailyGoalProgress,
            color: AppTheme.rosePink,
            icon: Icons.track_changes_rounded,
            gradient: AppTheme.purplePinkGradient,
          ),
          const SizedBox(height: 12),

          _ProgressTile(
            title: 'Latest Quiz Score',
            subtitle:
                '${appState.lastQuizScore} / ${appState.lastQuizTotal} correct • ${appState.quizzesTaken} quizzes taken',
            progress: quizProgress,
            color: AppTheme.vibrantPurple,
            icon: Icons.quiz_rounded,
            gradient: AppTheme.triColorGradient,
          ),
          const SizedBox(height: 12),

          _ProgressTile(
            title: 'Lessons Completed',
            subtitle: '${completedLessons.length} of $totalLessons lessons',
            progress: totalLessons == 0
                ? 0.0
                : completedLessons.length / totalLessons,
            color: AppTheme.royalBlue,
            icon: Icons.menu_book_rounded,
            gradient: AppTheme.bluePurpleGradient,
          ),
          const SizedBox(height: 12),

          _ProgressTile(
            title: 'Vocabulary Mastered',
            subtitle: '$masteredWords of $totalWords words',
            progress: totalWords == 0 ? 0.0 : masteredWords / totalWords,
            color: AppTheme.vibrantPurple,
            icon: Icons.style_rounded,
            gradient: AppTheme.purplePinkGradient,
          ),
          const SizedBox(height: 20),

          const Text(
            'Completed Lessons',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          if (completedLessons.isEmpty)
            const Text('No lessons completed yet.')
          else
            ...completedLessons.map(
              (lesson) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: const Icon(
                    Icons.check_circle_rounded,
                    color: AppTheme.successGreen,
                  ),
                  title: Text(
                    lesson.title,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text('${lesson.level} • +${lesson.xpReward} XP'),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ProgressTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final double progress;
  final Color color;
  final IconData icon;
  final Gradient gradient;

  const _ProgressTile({
    required this.title,
    required this.subtitle,
    required this.progress,
    required this.color,
    required this.icon,
    required this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                GradientIconBadge(icon: icon, gradient: gradient, size: 42),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        subtitle,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Text(
                  '${(progress * 100).round()}%',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress.clamp(0.0, 1.0),
                minHeight: 8,
                color: color,
                backgroundColor: color.withValues(alpha: 0.15),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

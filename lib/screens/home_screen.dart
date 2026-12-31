import 'package:flutter/material.dart';
import '../data/learning_data.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/gradient_widgets.dart';
import 'bookmarks_notes_screen.dart';
import 'daily_challenges_screen.dart';
import 'exercises_screen.dart';
import 'lesson_detail_screen.dart';
import 'quiz_screen.dart';
import 'search_screen.dart';
import 'sentence_builder_screen.dart';
import 'speaking_practice_screen.dart';
import 'vocabulary_screen.dart';
import 'word_arrangement_screen.dart';

class HomeScreen extends StatelessWidget {
  final AppState appState;
  final ValueChanged<int> onNavigateTab;

  const HomeScreen({
    super.key,
    required this.appState,
    required this.onNavigateTab,
  });

  static const List<Map<String, dynamic>> _popularTopics = [
    {
      'title': 'Daily Conversation',
      'subtitle': '12 lessons',
      'icon': Icons.chat_bubble_rounded,
      'gradient': AppTheme.bluePurpleGradient,
    },
    {
      'title': 'Business English',
      'subtitle': '8 lessons',
      'icon': Icons.work_rounded,
      'gradient': AppTheme.purplePinkGradient,
    },
    {
      'title': 'Travel & Culture',
      'subtitle': '10 lessons',
      'icon': Icons.flight_takeoff_rounded,
      'gradient': AppTheme.triColorGradient,
    },
    {
      'title': 'Grammar Mastery',
      'subtitle': '15 lessons',
      'icon': Icons.spellcheck_rounded,
      'gradient': AppTheme.bluePurpleGradient,
    },
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final nextLesson = LearningData.lessons.firstWhere(
      (l) => !appState.completedLessonIds.contains(l.id),
      orElse: () => LearningData.lessons.first,
    );
    final totalLessons = LearningData.lessons.length;
    final completedCount = appState.completedLessonIds.length;
    final overallProgress =
        totalLessons == 0 ? 0.0 : (completedCount / totalLessons).clamp(0.0, 1.0);

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            GradientIconBadge(
              icon: Icons.auto_stories_rounded,
              gradient: AppTheme.triColorGradient,
              size: 36,
            ),
            SizedBox(width: 10),
            Text(
              'Sentora',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => SearchScreen(appState: appState),
                ),
              );
            },
            icon: const Icon(Icons.search_rounded),
            tooltip: 'Search',
          ),
          _StatChip(
            icon: Icons.local_fire_department_rounded,
            label: '${appState.streakDays}d',
            color: AppTheme.rosePink,
          ),
          const SizedBox(width: 8),
          _StatChip(
            icon: Icons.bolt_rounded,
            label: '${appState.xp} XP',
            color: AppTheme.royalBlue,
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Welcome Message
          Text(
            'Welcome back, ${appState.userName}!',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Ready to build your English fluency today?',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),

          // Progress Section (Daily Goal + Course Progress)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.track_changes_rounded,
                            color: AppTheme.vibrantPurple,
                            size: 20,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Your Progress',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        'Level ${appState.level}',
                        style: const TextStyle(
                          color: AppTheme.vibrantPurple,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Daily Goal', style: TextStyle(fontSize: 13)),
                      Text(
                        '${appState.minutesCompletedToday} / ${appState.dailyGoalMinutes} min',
                        style: const TextStyle(
                          color: AppTheme.rosePink,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: appState.dailyGoalProgress,
                      minHeight: 8,
                      color: AppTheme.rosePink,
                      backgroundColor: const Color(0xFFFCE7F3),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Lessons Completed',
                          style: TextStyle(fontSize: 13)),
                      Text(
                        '$completedCount / $totalLessons',
                        style: const TextStyle(
                          color: AppTheme.royalBlue,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: overallProgress,
                      minHeight: 8,
                      color: AppTheme.royalBlue,
                      backgroundColor: const Color(0xFFDBEAFE),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Next Lesson Hero Banner
          IllustratedHeroBanner(
            badge: 'NEXT LESSON • ${nextLesson.level}',
            title: nextLesson.title,
            subtitle: nextLesson.subtitle,
            icon: Icons.school_rounded,
            actionLabel: 'Start Lesson',
            onAction: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => LessonDetailScreen(
                    lesson: nextLesson,
                    appState: appState,
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 14),
          Card(
            child: ListTile(
              leading: const GradientIconBadge(
                icon: Icons.extension_rounded,
                gradient: AppTheme.purplePinkGradient,
                size: 44,
              ),
              title: const Text(
                'Sentence Builder',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: const Text('Arrange words to form correct sentences'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => SentenceBuilderScreen(appState: appState),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: ListTile(
              leading: const GradientIconBadge(
                icon: Icons.translate_rounded,
                gradient: AppTheme.bluePurpleGradient,
                size: 44,
              ),
              title: const Text(
                'Vocabulary Builder',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: const Text('Meanings, pronunciation & favorites'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => VocabularyScreen(appState: appState),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: ListTile(
              leading: const GradientIconBadge(
                icon: Icons.fact_check_rounded,
                gradient: AppTheme.triColorGradient,
                size: 44,
              ),
              title: const Text(
                'Interactive Exercises',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: const Text('Fill blanks, word match & fix sentences'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => ExercisesScreen(appState: appState),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: ListTile(
              leading: const GradientIconBadge(
                icon: Icons.quiz_rounded,
                gradient: AppTheme.purplePinkGradient,
                size: 44,
              ),
              title: const Text(
                'Interactive Quiz',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: const Text('4-option questions, live score & results'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => QuizScreen(appState: appState),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: ListTile(
              leading: const GradientIconBadge(
                icon: Icons.abc_rounded,
                gradient: AppTheme.bluePurpleGradient,
                size: 44,
              ),
              title: const Text(
                'Word Arrangement Game',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: const Text('Unscramble letters with hints & score'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => WordArrangementScreen(appState: appState),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: ListTile(
              leading: const GradientIconBadge(
                icon: Icons.mic_rounded,
                gradient: AppTheme.purplePinkGradient,
                size: 44,
              ),
              title: const Text(
                'Speaking Practice',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: const Text('Speech recognition & pronunciation score'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => SpeakingPracticeScreen(appState: appState),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: ListTile(
              leading: const GradientIconBadge(
                icon: Icons.emoji_events_rounded,
                gradient: AppTheme.triColorGradient,
                size: 44,
              ),
              title: const Text(
                'Daily Challenges',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: const Text('Points, rewards & achievement badges'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => DailyChallengesScreen(appState: appState),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: ListTile(
              leading: const GradientIconBadge(
                icon: Icons.bookmarks_rounded,
                gradient: AppTheme.purplePinkGradient,
                size: 44,
              ),
              title: const Text(
                'Bookmarks & Notes',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: const Text('Saved lessons & personal study notes'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => BookmarksNotesScreen(appState: appState),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 24),

          // Daily Lessons Section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Daily Lessons',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              TextButton(
                onPressed: () => onNavigateTab(1),
                child: const Text('See All'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 136,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: LearningData.lessons.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final lesson = LearningData.lessons[index];
                final done = appState.completedLessonIds.contains(lesson.id);
                return SizedBox(
                  width: 210,
                  child: Card(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(22),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => LessonDetailScreen(
                              lesson: lesson,
                              appState: appState,
                            ),
                          ),
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppTheme.vibrantPurple
                                        .withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    lesson.level,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.vibrantPurple,
                                    ),
                                  ),
                                ),
                                Icon(
                                  done
                                      ? Icons.check_circle_rounded
                                      : Icons.play_circle_outline_rounded,
                                  size: 20,
                                  color: done
                                      ? AppTheme.successGreen
                                      : AppTheme.royalBlue,
                                ),
                              ],
                            ),
                            const Spacer(),
                            Text(
                              lesson.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${lesson.durationMinutes} min • +${lesson.xpReward} XP',
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 24),

          // Popular Topics Section
          const Text(
            'Popular Topics',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _popularTopics.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.35,
            ),
            itemBuilder: (context, index) {
              final topic = _popularTopics[index];
              return Card(
                child: InkWell(
                  borderRadius: BorderRadius.circular(22),
                  onTap: () => onNavigateTab(1),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        GradientIconBadge(
                          icon: topic['icon'] as IconData,
                          gradient: topic['gradient'] as Gradient,
                          size: 40,
                        ),
                        const Spacer(),
                        Text(
                          topic['title'] as String,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          topic['subtitle'] as String,
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _StatChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

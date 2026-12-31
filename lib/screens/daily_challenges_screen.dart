import 'package:flutter/material.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/gradient_widgets.dart';

class DailyChallengesScreen extends StatefulWidget {
  final AppState appState;

  const DailyChallengesScreen({super.key, required this.appState});

  @override
  State<DailyChallengesScreen> createState() => _DailyChallengesScreenState();
}

class _DailyChallengesScreenState extends State<DailyChallengesScreen> {
  final Set<String> _claimedIds = {};

  void _claimReward(String id, int points) {
    if (_claimedIds.contains(id)) return;
    setState(() => _claimedIds.add(id));
    widget.appState.recordQuizCompletion(points ~/ 15, 2);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Reward claimed! +$points XP added.'),
        backgroundColor: AppTheme.successGreen,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final challenges = [
      {
        'id': 'c1',
        'title': 'Complete 1 Lesson',
        'subtitle': 'Finish any grammar or conversation lesson today',
        'points': 30,
        'done': widget.appState.completedLessonIds.isNotEmpty,
        'icon': Icons.menu_book_rounded,
      },
      {
        'id': 'c2',
        'title': 'Master 2 Vocabulary Words',
        'subtitle': 'Review flashcards or vocabulary builder',
        'points': 30,
        'done': widget.appState.masteredWordIds.length >= 2,
        'icon': Icons.style_rounded,
      },
      {
        'id': 'c3',
        'title': 'Reach 5 Minutes Today',
        'subtitle': 'Stay consistent with your daily goal',
        'points': 45,
        'done': widget.appState.minutesCompletedToday >= 5,
        'icon': Icons.timer_rounded,
      },
    ];

    final badges = [
      {
        'title': 'First Step',
        'desc': 'Complete 1 lesson',
        'unlocked': widget.appState.completedLessonIds.isNotEmpty,
        'icon': Icons.star_rounded,
        'gradient': AppTheme.bluePurpleGradient,
      },
      {
        'title': 'Word Collector',
        'desc': 'Master 2+ words',
        'unlocked': widget.appState.masteredWordIds.length >= 2,
        'icon': Icons.auto_awesome_rounded,
        'gradient': AppTheme.purplePinkGradient,
      },
      {
        'title': 'Streak Hero',
        'desc': '3+ day streak',
        'unlocked': widget.appState.streakDays >= 3,
        'icon': Icons.local_fire_department_rounded,
        'gradient': AppTheme.triColorGradient,
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Daily Challenges',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            "Today's Challenges",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          ...challenges.map((c) {
            final id = c['id'] as String;
            final done = c['done'] as bool;
            final claimed = _claimedIds.contains(id);
            final points = c['points'] as int;

            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: GradientIconBadge(
                  icon: c['icon'] as IconData,
                  gradient: done
                      ? AppTheme.purplePinkGradient
                      : AppTheme.bluePurpleGradient,
                  size: 44,
                ),
                title: Text(
                  c['title'] as String,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text('${c['subtitle']} • +$points XP'),
                trailing: claimed
                    ? const Icon(
                        Icons.check_circle_rounded,
                        color: AppTheme.successGreen,
                      )
                    : ElevatedButton(
                        onPressed:
                            done ? () => _claimReward(id, points) : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.rosePink,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                        ),
                        child: Text(done ? 'Claim' : 'Locked'),
                      ),
              ),
            );
          }),
          const SizedBox(height: 20),
          const Text(
            'Achievement Badges',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: badges.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 0.85,
            ),
            itemBuilder: (context, index) {
              final b = badges[index];
              final unlocked = b['unlocked'] as bool;
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Opacity(
                        opacity: unlocked ? 1.0 : 0.35,
                        child: GradientIconBadge(
                          icon: b['icon'] as IconData,
                          gradient: b['gradient'] as Gradient,
                          size: 44,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        b['title'] as String,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        b['desc'] as String,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              fontSize: 10,
                            ),
                      ),
                    ],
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

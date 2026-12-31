import 'package:flutter/material.dart';
import '../models/learning_models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';

class LessonDetailScreen extends StatefulWidget {
  final Lesson lesson;
  final AppState appState;

  const LessonDetailScreen({
    super.key,
    required this.lesson,
    required this.appState,
  });

  @override
  State<LessonDetailScreen> createState() => _LessonDetailScreenState();
}

class _LessonDetailScreenState extends State<LessonDetailScreen> {
  int? _selectedOption;
  bool _lessonCompleted = false;

  void _completeLesson() {
    if (_lessonCompleted) return;
    widget.appState.completeLesson(
      widget.lesson.id,
      widget.lesson.xpReward,
      widget.lesson.durationMinutes,
    );
    setState(() {
      _lessonCompleted = true;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Lesson completed! +${widget.lesson.xpReward} XP earned.',
        ),
        backgroundColor: AppTheme.successGreen,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lesson = widget.lesson;
    final check = lesson.checkQuestion;

    return Scaffold(
      appBar: AppBar(
        title: Text(lesson.title),
        actions: [
          IconButton(
            onPressed: () {
              widget.appState.toggleBookmarkLesson(lesson.id);
              setState(() {});
            },
            icon: Icon(
              widget.appState.bookmarkedLessonIds.contains(lesson.id)
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_border_rounded,
              color: AppTheme.rosePink,
            ),
            tooltip: 'Bookmark Lesson',
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Key Vocabulary',
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          ...lesson.vocabulary.map(
            (word) => Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          word.word,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          word.phonetic,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                        const Spacer(),
                        Chip(
                          label: Text(word.partOfSpeech),
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(word.definition),
                    const SizedBox(height: 8),
                    Text(
                      '"${word.example}"',
                      style: TextStyle(
                        fontStyle: FontStyle.italic,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Grammar Tip',
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Card(
            color: AppTheme.primaryIndigo.withValues(alpha: 0.08),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    lesson.grammarTip.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(lesson.grammarTip.rule),
                  const SizedBox(height: 8),
                  Text(
                    'Example: ${lesson.grammarTip.example}',
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Quick Check',
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    check.prompt,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...List.generate(check.options.length, (i) {
                    final isSelected = _selectedOption == i;
                    final isCorrect = i == check.correctIndex;
                    Color? tileColor;
                    if (_selectedOption != null) {
                      if (isCorrect) {
                        tileColor =
                            AppTheme.successGreen.withValues(alpha: 0.15);
                      } else if (isSelected) {
                        tileColor = AppTheme.errorCoral.withValues(alpha: 0.15);
                      }
                    }

                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      decoration: BoxDecoration(
                        color: tileColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected
                              ? Theme.of(context).colorScheme.primary
                              : Theme.of(context).dividerColor,
                        ),
                      ),
                      child: ListTile(
                        title: Text(check.options[i]),
                        onTap: _selectedOption == null
                            ? () {
                                setState(() => _selectedOption = i);
                                if (i == check.correctIndex) {
                                  _completeLesson();
                                }
                              }
                            : null,
                      ),
                    );
                  }),
                  if (_selectedOption != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      check.explanation,
                      style: TextStyle(
                        color: _selectedOption == check.correctIndex
                            ? AppTheme.successGreen
                            : AppTheme.errorCoral,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _lessonCompleted
                ? () => Navigator.of(context).pop()
                : _completeLesson,
            child: Text(
              _lessonCompleted ? 'Back to Lessons' : 'Complete Lesson',
            ),
          ),
        ],
      ),
    );
  }
}

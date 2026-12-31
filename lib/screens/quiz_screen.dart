import 'package:flutter/material.dart';
import '../data/learning_data.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';

class QuizScreen extends StatefulWidget {
  final AppState appState;

  const QuizScreen({super.key, required this.appState});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int _questionIndex = 0;
  int? _selectedOption;
  int _score = 0;
  bool _finished = false;

  void _selectOption(int index) {
    if (_selectedOption != null) return;
    final question = LearningData.quizQuestions[_questionIndex];
    setState(() {
      _selectedOption = index;
      if (index == question.correctIndex) {
        _score++;
      }
    });
  }

  void _nextQuestion() {
    if (_questionIndex + 1 < LearningData.quizQuestions.length) {
      setState(() {
        _questionIndex++;
        _selectedOption = null;
      });
    } else {
      widget.appState.recordQuizCompletion(
        _score,
        LearningData.quizQuestions.length,
      );
      setState(() {
        _finished = true;
      });
    }
  }

  void _restartQuiz() {
    setState(() {
      _questionIndex = 0;
      _selectedOption = null;
      _score = 0;
      _finished = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_finished) {
      final total = LearningData.quizQuestions.length;
      return Scaffold(
        appBar: AppBar(title: const Text('Quiz Complete')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.emoji_events_rounded,
                      size: 64,
                      color: AppTheme.accentAmber,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      '$_score / $total Correct',
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'You earned +${_score * 15} XP!',
                      style: TextStyle(
                        fontSize: 16,
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: _restartQuiz,
                      child: const Text('Try Again'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    final question = LearningData.quizQuestions[_questionIndex];
    final total = LearningData.quizQuestions.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Daily Quiz',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: Text(
                'Score: $_score',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.rosePink,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                '${_questionIndex + 1} / $total',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LinearProgressIndicator(
              value: (_questionIndex + 1) / total,
              borderRadius: BorderRadius.circular(8),
              minHeight: 8,
            ),
            const SizedBox(height: 20),
            Align(
              alignment: Alignment.centerLeft,
              child: Chip(label: Text(question.category)),
            ),
            const SizedBox(height: 12),
            Text(
              question.prompt,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            ...List.generate(question.options.length, (i) {
              final isSelected = _selectedOption == i;
              final isCorrect = i == question.correctIndex;
              Color? bgColor;
              if (_selectedOption != null) {
                if (isCorrect) {
                  bgColor = AppTheme.successGreen.withValues(alpha: 0.16);
                } else if (isSelected) {
                  bgColor = AppTheme.errorCoral.withValues(alpha: 0.16);
                }
              }

              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isSelected
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(context).dividerColor,
                  ),
                ),
                child: ListTile(
                  title: Text(question.options[i]),
                  onTap: () => _selectOption(i),
                ),
              );
            }),
            if (_selectedOption != null) ...[
              const SizedBox(height: 12),
              Card(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Text(question.explanation),
                ),
              ),
              const Spacer(),
              ElevatedButton(
                onPressed: _nextQuestion,
                child: Text(
                  _questionIndex + 1 < total ? 'Next Question' : 'See Results',
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

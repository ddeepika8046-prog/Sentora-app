import 'package:flutter/material.dart';
import '../data/learning_data.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';

class FlashcardsScreen extends StatefulWidget {
  final AppState appState;

  const FlashcardsScreen({super.key, required this.appState});

  @override
  State<FlashcardsScreen> createState() => _FlashcardsScreenState();
}

class _FlashcardsScreenState extends State<FlashcardsScreen> {
  int _currentIndex = 0;
  bool _showBack = false;

  void _nextCard({required bool mastered}) {
    final word = LearningData.allVocabulary[_currentIndex];
    if (mastered) {
      widget.appState.markWordMastered(word.id);
    } else {
      widget.appState.unmarkWordMastered(word.id);
    }

    setState(() {
      _showBack = false;
      _currentIndex = (_currentIndex + 1) % LearningData.allVocabulary.length;
    });
  }

  @override
  Widget build(BuildContext context) {
    final words = LearningData.allVocabulary;
    final word = words[_currentIndex];

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Flashcards',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                '${_currentIndex + 1} / ${words.length}',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppTheme.vibrantPurple,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: (_currentIndex + 1) / words.length,
                minHeight: 8,
                color: AppTheme.rosePink,
                backgroundColor: const Color(0xFFFCE7F3),
              ),
            ),
            const Spacer(),
            GestureDetector(
              onTap: () => setState(() => _showBack = !_showBack),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 280),
                child: Container(
                  key: ValueKey(_showBack),
                  width: double.infinity,
                  height: 310,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: _showBack
                        ? AppTheme.purplePinkGradient
                        : AppTheme.bluePurpleGradient,
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.vibrantPurple.withValues(alpha: 0.25),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: _showBack
                      ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.lightbulb_rounded,
                              color: Colors.white,
                              size: 36,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              word.definition,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              '"${word.example}"',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontStyle: FontStyle.italic,
                                color: Colors.white.withValues(alpha: 0.9),
                              ),
                            ),
                          ],
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                '${word.level} • ${word.partOfSpeech}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                            Text(
                              word.word,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 36,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              word.phonetic,
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.white.withValues(alpha: 0.9),
                              ),
                            ),
                            const SizedBox(height: 28),
                            Text(
                              'Tap card to reveal meaning',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.8),
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ),
            const Spacer(),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _nextCard(mastered: false),
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('Still Learning'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.royalBlue,
                      side: const BorderSide(color: AppTheme.royalBlue),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _nextCard(mastered: true),
                    icon: const Icon(Icons.check_rounded),
                    label: const Text('Got It!'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.rosePink,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

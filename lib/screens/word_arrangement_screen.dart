import 'package:flutter/material.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';

class _WordPuzzle {
  final String answer;
  final String hint;
  final List<String> scrambled;

  const _WordPuzzle({
    required this.answer,
    required this.hint,
    required this.scrambled,
  });
}

class WordArrangementScreen extends StatefulWidget {
  final AppState appState;

  const WordArrangementScreen({super.key, required this.appState});

  @override
  State<WordArrangementScreen> createState() => _WordArrangementScreenState();
}

class _WordArrangementScreenState extends State<WordArrangementScreen> {
  static const List<_WordPuzzle> _puzzles = [
    _WordPuzzle(
      answer: 'FLUENT',
      hint: 'Able to speak a language easily and accurately',
      scrambled: ['L', 'F', 'T', 'U', 'N', 'E'],
    ),
    _WordPuzzle(
      answer: 'POLITE',
      hint: 'Showing good manners and respect',
      scrambled: ['O', 'P', 'I', 'L', 'E', 'T'],
    ),
    _WordPuzzle(
      answer: 'GREET',
      hint: 'To welcome someone when meeting them',
      scrambled: ['E', 'G', 'T', 'R', 'E'],
    ),
  ];

  int _index = 0;
  int _score = 0;
  bool _showHint = false;
  bool? _isCorrect;
  final List<int> _selectedLetterIndices = [];

  _WordPuzzle get _current => _puzzles[_index];

  void _tapLetter(int bankIndex) {
    if (_isCorrect != null) return;
    setState(() {
      if (!_selectedLetterIndices.contains(bankIndex)) {
        _selectedLetterIndices.add(bankIndex);
      }
    });
  }

  void _removeLetterAt(int pos) {
    if (_isCorrect != null) return;
    setState(() {
      _selectedLetterIndices.removeAt(pos);
    });
  }

  void _clear() {
    setState(() {
      _selectedLetterIndices.clear();
      _isCorrect = null;
    });
  }

  void _checkAnswer() {
    final guess =
        _selectedLetterIndices.map((i) => _current.scrambled[i]).join();
    final correct = guess == _current.answer;

    setState(() {
      _isCorrect = correct;
      if (correct) {
        _score += _showHint ? 10 : 20;
      }
    });

    if (correct) {
      widget.appState.recordQuizCompletion(1, 2);
    }
  }

  void _nextPuzzle() {
    setState(() {
      _index = (_index + 1) % _puzzles.length;
      _selectedLetterIndices.clear();
      _showHint = false;
      _isCorrect = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final builtLetters =
        _selectedLetterIndices.map((i) => _current.scrambled[i]).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Word Arrangement',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                'Score: $_score',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.rosePink,
                  fontSize: 15,
                ),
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
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Word ${_index + 1} of ${_puzzles.length}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.vibrantPurple,
                  ),
                ),
                TextButton.icon(
                  onPressed: () => setState(() => _showHint = true),
                  icon: const Icon(
                    Icons.lightbulb_outline_rounded,
                    color: AppTheme.rosePink,
                  ),
                  label: const Text(
                    'Hint',
                    style: TextStyle(
                      color: AppTheme.rosePink,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            if (_showHint) ...[
              Card(
                color: AppTheme.vibrantPurple.withValues(alpha: 0.08),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    'Hint: ${_current.hint}',
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
            const SizedBox(height: 8),

            // Answer Slots
            Container(
              minHeight: 84,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: _isCorrect == null
                      ? AppTheme.vibrantPurple.withValues(alpha: 0.35)
                      : (_isCorrect!
                          ? AppTheme.successGreen
                          : AppTheme.errorCoral),
                  width: 2,
                ),
              ),
              child: builtLetters.isEmpty
                  ? Center(
                      child: Text(
                        'Tap letters below to form the word',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                            ),
                      ),
                    )
                  : Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 8,
                      runSpacing: 8,
                      children: List.generate(builtLetters.length, (pos) {
                        return ActionChip(
                          label: Text(
                            builtLetters[pos],
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                          backgroundColor: AppTheme.vibrantPurple,
                          onPressed: () => _removeLetterAt(pos),
                        );
                      }),
                    ),
            ),
            const SizedBox(height: 28),

            // Scrambled Letters
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 10,
              runSpacing: 10,
              children: List.generate(_current.scrambled.length, (i) {
                final isUsed = _selectedLetterIndices.contains(i);
                return ChoiceChip(
                  label: Text(
                    _current.scrambled[i],
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  selected: isUsed,
                  onSelected: isUsed ? null : (_) => _tapLetter(i),
                );
              }),
            ),
            const Spacer(),

            if (_isCorrect != null) ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: (_isCorrect!
                          ? AppTheme.successGreen
                          : AppTheme.errorCoral)
                      .withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  _isCorrect!
                      ? 'Correct! "${_current.answer}"'
                      : 'Try again! Correct word: "${_current.answer}"',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: _isCorrect!
                        ? AppTheme.successGreen
                        : AppTheme.errorCoral,
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],

            Row(
              children: [
                OutlinedButton(
                  onPressed: _clear,
                  child: const Text('Clear'),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isCorrect != null
                        ? _nextPuzzle
                        : (builtLetters.isEmpty ? null : _checkAnswer),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _isCorrect != null
                          ? AppTheme.rosePink
                          : AppTheme.vibrantPurple,
                    ),
                    child: Text(
                      _isCorrect != null ? 'Next Word' : 'Check Answer',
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

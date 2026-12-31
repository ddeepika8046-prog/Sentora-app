import 'package:flutter/material.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';

class _SentencePrompt {
  final String prompt;
  final List<String> correctWords;
  final List<String> shuffledWords;

  const _SentencePrompt({
    required this.prompt,
    required this.correctWords,
    required this.shuffledWords,
  });
}

class SentenceBuilderScreen extends StatefulWidget {
  final AppState appState;

  const SentenceBuilderScreen({super.key, required this.appState});

  @override
  State<SentenceBuilderScreen> createState() => _SentenceBuilderScreenState();
}

class _SentenceBuilderScreenState extends State<SentenceBuilderScreen> {
  static const List<_SentencePrompt> _prompts = [
    _SentencePrompt(
      prompt: 'Arrange the words to greet someone politely:',
      correctWords: ['It', 'is', 'nice', 'to', 'meet', 'you'],
      shuffledWords: ['meet', 'It', 'you', 'nice', 'is', 'to'],
    ),
    _SentencePrompt(
      prompt: 'Build a sentence about your daily routine:',
      correctWords: ['I', 'always', 'check', 'my', 'morning', 'schedule'],
      shuffledWords: ['schedule', 'always', 'I', 'morning', 'my', 'check'],
    ),
    _SentencePrompt(
      prompt: 'Make a polite workplace request:',
      correctWords: ['Could', 'you', 'please', 'share', 'the', 'report'],
      shuffledWords: ['report', 'please', 'Could', 'the', 'you', 'share'],
    ),
  ];

  int _index = 0;
  final List<int> _selectedWordIndices = [];
  bool? _isCorrect;

  _SentencePrompt get _current => _prompts[_index];

  void _toggleWord(int bankIndex) {
    if (_isCorrect != null) return;
    setState(() {
      if (_selectedWordIndices.contains(bankIndex)) {
        _selectedWordIndices.remove(bankIndex);
      } else {
        _selectedWordIndices.add(bankIndex);
      }
    });
  }

  void _removeSelectedAt(int position) {
    if (_isCorrect != null) return;
    setState(() {
      _selectedWordIndices.removeAt(position);
    });
  }

  void _clearSelection() {
    setState(() {
      _selectedWordIndices.clear();
      _isCorrect = null;
    });
  }

  void _checkAnswer() {
    final built =
        _selectedWordIndices.map((i) => _current.shuffledWords[i]).toList();
    final correct = built.length == _current.correctWords.length &&
        List.generate(built.length, (i) => built[i] == _current.correctWords[i])
            .every((e) => e);

    setState(() {
      _isCorrect = correct;
    });

    if (correct) {
      widget.appState.recordQuizCompletion(1, 2);
    }
  }

  void _nextPrompt() {
    setState(() {
      _index = (_index + 1) % _prompts.length;
      _selectedWordIndices.clear();
      _isCorrect = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final builtWords =
        _selectedWordIndices.map((i) => _current.shuffledWords[i]).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Sentence Builder',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                '${_index + 1} / ${_prompts.length}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.vibrantPurple,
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
            Text(
              _current.prompt,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            // Sentence Construction Area
            Container(
              minHeight: 120,
              padding: const EdgeInsets.all(16),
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
              child: builtWords.isEmpty
                  ? Center(
                      child: Text(
                        'Tap words below to build your sentence',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                            ),
                      ),
                    )
                  : Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: List.generate(builtWords.length, (pos) {
                        return ActionChip(
                          label: Text(
                            builtWords[pos],
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          backgroundColor: AppTheme.vibrantPurple,
                          onPressed: () => _removeSelectedAt(pos),
                        );
                      }),
                    ),
            ),
            const SizedBox(height: 24),

            // Word Bank
            const Text(
              'Word Bank',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: List.generate(_current.shuffledWords.length, (i) {
                final isUsed = _selectedWordIndices.contains(i);
                return ChoiceChip(
                  label: Text(_current.shuffledWords[i]),
                  selected: isUsed,
                  onSelected: isUsed ? null : (_) => _toggleWord(i),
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
                      ? 'Great job! +15 XP earned.'
                      : 'Not quite. Correct: "${_current.correctWords.join(' ')}"',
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
                  onPressed: _clearSelection,
                  child: const Text('Clear'),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isCorrect != null
                        ? _nextPrompt
                        : (builtWords.isEmpty ? null : _checkAnswer),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _isCorrect != null
                          ? AppTheme.rosePink
                          : AppTheme.vibrantPurple,
                    ),
                    child: Text(
                      _isCorrect != null ? 'Next Sentence' : 'Check Answer',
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

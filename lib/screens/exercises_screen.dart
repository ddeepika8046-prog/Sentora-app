import 'package:flutter/material.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';

class ExercisesScreen extends StatelessWidget {
  final AppState appState;

  const ExercisesScreen({super.key, required this.appState});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'Exercises',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          bottom: const TabBar(
            indicatorColor: AppTheme.rosePink,
            labelColor: AppTheme.vibrantPurple,
            tabs: [
              Tab(text: 'Fill Blanks'),
              Tab(text: 'Word Match'),
              Tab(text: 'Fix Sentence'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _FillBlanksTab(appState: appState),
            _WordMatchTab(appState: appState),
            _SentenceCorrectionTab(appState: appState),
          ],
        ),
      ),
    );
  }
}

class _FillBlanksTab extends StatefulWidget {
  final AppState appState;

  const _FillBlanksTab({required this.appState});

  @override
  State<_FillBlanksTab> createState() => _FillBlanksTabState();
}

class _FillBlanksTabState extends State<_FillBlanksTab> {
  static const List<Map<String, dynamic>> _items = [
    {
      'sentence': 'She always ___ her neighbors with a warm smile.',
      'options': ['greets', 'greet', 'greeting', 'greeted'],
      'answer': 0,
    },
    {
      'sentence': 'I usually ___ by train to the office.',
      'options': ['commutes', 'commuting', 'commute', 'commuted'],
      'answer': 2,
    },
    {
      'sentence': 'Our team will ___ on the new design.',
      'options': ['collaborate', 'resilient', 'polite', 'schedule'],
      'answer': 0,
    },
  ];

  int _index = 0;
  int? _selected;

  @override
  Widget build(BuildContext context) {
    final item = _items[_index];
    final options = item['options'] as List<String>;
    final answer = item['answer'] as int;

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Question ${_index + 1} of ${_items.length}',
            style: const TextStyle(
              color: AppTheme.vibrantPurple,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                item['sentence'] as String,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          ...List.generate(options.length, (i) {
            final isSelected = _selected == i;
            final isCorrect = i == answer;
            Color? bgColor;
            if (_selected != null) {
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
                      ? AppTheme.vibrantPurple
                      : Theme.of(context).dividerColor,
                ),
              ),
              child: ListTile(
                title: Text(options[i]),
                onTap: _selected == null
                    ? () {
                        setState(() => _selected = i);
                        if (i == answer) {
                          widget.appState.recordQuizCompletion(1, 2);
                        }
                      }
                    : null,
              ),
            );
          }),
          const Spacer(),
          if (_selected != null)
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _index = (_index + 1) % _items.length;
                  _selected = null;
                });
              },
              child: const Text('Next'),
            ),
        ],
      ),
    );
  }
}

class _WordMatchTab extends StatefulWidget {
  final AppState appState;

  const _WordMatchTab({required this.appState});

  @override
  State<_WordMatchTab> createState() => _WordMatchTabState();
}

class _WordMatchTabState extends State<_WordMatchTab> {
  static const Map<String, String> _pairs = {
    'Polite': 'Showing good manners',
    'Fluent': 'Speaking easily and accurately',
    'Resilient': 'Recovering quickly from setbacks',
  };

  final List<String> _words = _pairs.keys.toList();
  final List<String> _meanings = [
    'Recovering quickly from setbacks',
    'Showing good manners',
    'Speaking easily and accurately',
  ];

  String? _selectedWord;
  final Set<String> _matchedWords = {};

  void _tapMeaning(String meaning) {
    if (_selectedWord == null) return;
    if (_pairs[_selectedWord] == meaning) {
      setState(() {
        _matchedWords.add(_selectedWord!);
        _selectedWord = null;
      });
      widget.appState.recordQuizCompletion(1, 2);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Not a match — try again!'),
          backgroundColor: AppTheme.errorCoral,
          duration: Duration(seconds: 1),
        ),
      );
      setState(() => _selectedWord = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Tap a word, then tap its matching meaning:',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    children: _words.map((word) {
                      final matched = _matchedWords.contains(word);
                      final selected = _selectedWord == word;
                      return Card(
                        color: matched
                            ? AppTheme.successGreen.withValues(alpha: 0.16)
                            : (selected
                                ? AppTheme.vibrantPurple.withValues(alpha: 0.16)
                                : null),
                        child: ListTile(
                          title: Text(
                            word,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          onTap: matched
                              ? null
                              : () => setState(() => _selectedWord = word),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    children: _meanings.map((meaning) {
                      final matched = _matchedWords
                          .any((w) => _pairs[w] == meaning);
                      return Card(
                        color: matched
                            ? AppTheme.successGreen.withValues(alpha: 0.16)
                            : null,
                        child: ListTile(
                          title: Text(
                            meaning,
                            style: const TextStyle(fontSize: 13),
                          ),
                          onTap: matched ? null : () => _tapMeaning(meaning),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
          if (_matchedWords.length == _pairs.length)
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _matchedWords.clear();
                  _selectedWord = null;
                });
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.rosePink,
              ),
              child: const Text('Play Again'),
            ),
        ],
      ),
    );
  }
}

class _SentenceCorrectionTab extends StatefulWidget {
  final AppState appState;

  const _SentenceCorrectionTab({required this.appState});

  @override
  State<_SentenceCorrectionTab> createState() => _SentenceCorrectionTabState();
}

class _SentenceCorrectionTabState extends State<_SentenceCorrectionTab> {
  static const List<Map<String, dynamic>> _items = [
    {
      'incorrect': 'She are very polite to everyone.',
      'options': [
        'She is very polite to everyone.',
        'She am very polite to everyone.',
        'She be very polite to everyone.',
      ],
      'answer': 0,
    },
    {
      'incorrect': 'I check always my schedule at 8 AM.',
      'options': [
        'I check my schedule always at 8 AM.',
        'I always check my schedule at 8 AM.',
        'Always I check my schedule at 8 AM.',
      ],
      'answer': 1,
    },
  ];

  int _index = 0;
  int? _selected;

  @override
  Widget build(BuildContext context) {
    final item = _items[_index];
    final options = item['options'] as List<String>;
    final answer = item['answer'] as int;

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Choose the corrected sentence:',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          Card(
            color: AppTheme.errorCoral.withValues(alpha: 0.1),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                item['incorrect'] as String,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  decoration: TextDecoration.lineThrough,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          ...List.generate(options.length, (i) {
            final isSelected = _selected == i;
            final isCorrect = i == answer;
            Color? bgColor;
            if (_selected != null) {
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
                      ? AppTheme.vibrantPurple
                      : Theme.of(context).dividerColor,
                ),
              ),
              child: ListTile(
                title: Text(options[i]),
                onTap: _selected == null
                    ? () {
                        setState(() => _selected = i);
                        if (i == answer) {
                          widget.appState.recordQuizCompletion(1, 2);
                        }
                      }
                    : null,
              ),
            );
          }),
          const Spacer(),
          if (_selected != null)
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _index = (_index + 1) % _items.length;
                  _selected = null;
                });
              },
              child: const Text('Next Sentence'),
            ),
        ],
      ),
    );
  }
}

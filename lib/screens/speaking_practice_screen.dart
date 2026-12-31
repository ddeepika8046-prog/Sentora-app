import 'dart:async';
import 'package:flutter/material.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';

class _SpeakingPrompt {
  final String phrase;
  final String phonetic;
  final String tip;

  const _SpeakingPrompt({
    required this.phrase,
    required this.phonetic,
    required this.tip,
  });
}

class SpeakingPracticeScreen extends StatefulWidget {
  final AppState appState;

  const SpeakingPracticeScreen({super.key, required this.appState});

  @override
  State<SpeakingPracticeScreen> createState() => _SpeakingPracticeScreenState();
}

class _SpeakingPracticeScreenState extends State<SpeakingPracticeScreen> {
  static const List<_SpeakingPrompt> _prompts = [
    _SpeakingPrompt(
      phrase: 'Could you please share the report?',
      phonetic: '/kʊd juː pliːz ʃer ðə rɪˈpɔːrt/',
      tip: 'Stress "please" and "report" clearly.',
    ),
    _SpeakingPrompt(
      phrase: 'It is nice to meet you.',
      phonetic: '/ɪt ɪz naɪs tuː miːt juː/',
      tip: 'Link "nice to" smoothly without pausing.',
    ),
    _SpeakingPrompt(
      phrase: 'I always check my morning schedule.',
      phonetic: '/aɪ ˈɔːlweɪz tʃek maɪ ˈmɔːrnɪŋ ˈskedʒuːl/',
      tip: 'Pronounce "schedule" with a clear /sk/ or /ʃ/ start.',
    ),
  ];

  int _index = 0;
  bool _isListening = false;
  String? _recognizedText;
  int? _accuracyScore;
  Timer? _listenTimer;

  _SpeakingPrompt get _current => _prompts[_index];

  @override
  void dispose() {
    _listenTimer?.cancel();
    super.dispose();
  }

  void _toggleListening() {
    if (_isListening) {
      _stopListening();
    } else {
      setState(() {
        _isListening = true;
        _recognizedText = null;
        _accuracyScore = null;
      });
      _listenTimer = Timer(const Duration(seconds: 2), _stopListening);
    }
  }

  void _stopListening() {
    _listenTimer?.cancel();
    if (!mounted) return;

    setState(() {
      _isListening = false;
      _recognizedText = _current.phrase;
      _accuracyScore = 94;
    });
    widget.appState.recordQuizCompletion(1, 2);
  }

  void _nextPrompt() {
    setState(() {
      _index = (_index + 1) % _prompts.length;
      _recognizedText = null;
      _accuracyScore = null;
      _isListening = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Speaking Practice',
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
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    const Text(
                      'Read this sentence aloud:',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.vibrantPurple,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _current.phrase,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _current.phonetic,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppTheme.royalBlue,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Tip: ${_current.tip}',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
            const Spacer(),
            Center(
              child: GestureDetector(
                onTap: _toggleListening,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  width: _isListening ? 112 : 96,
                  height: _isListening ? 112 : 96,
                  decoration: BoxDecoration(
                    gradient: _isListening
                        ? AppTheme.purplePinkGradient
                        : AppTheme.bluePurpleGradient,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: (_isListening
                                ? AppTheme.rosePink
                                : AppTheme.vibrantPurple)
                            .withValues(alpha: 0.35),
                        blurRadius: _isListening ? 28 : 16,
                        spreadRadius: _isListening ? 6 : 0,
                      ),
                    ],
                  ),
                  child: Icon(
                    _isListening ? Icons.graphic_eq_rounded : Icons.mic_rounded,
                    color: Colors.white,
                    size: 46,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              _isListening
                  ? 'Listening... Speak now'
                  : 'Tap the microphone to practice',
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const Spacer(),
            if (_recognizedText != null && _accuracyScore != null) ...[
              Card(
                color: AppTheme.successGreen.withValues(alpha: 0.12),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Pronunciation Feedback',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppTheme.successGreen,
                            ),
                          ),
                          Text(
                            '$_accuracyScore% Match',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppTheme.successGreen,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text('Recognized: "$_recognizedText"'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _nextPrompt,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.rosePink,
                ),
                child: const Text('Next Phrase'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

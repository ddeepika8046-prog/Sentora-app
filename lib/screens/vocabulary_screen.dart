import 'package:flutter/material.dart';
import '../data/learning_data.dart';
import '../models/learning_models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/gradient_widgets.dart';

class VocabularyScreen extends StatefulWidget {
  final AppState appState;

  const VocabularyScreen({super.key, required this.appState});

  @override
  State<VocabularyScreen> createState() => _VocabularyScreenState();
}

class _VocabularyScreenState extends State<VocabularyScreen> {
  bool _favoritesOnly = false;

  static const List<IconData> _wordIcons = [
    Icons.waving_hand_rounded,
    Icons.sentiment_satisfied_alt_rounded,
    Icons.calendar_today_rounded,
    Icons.directions_train_rounded,
    Icons.record_voice_over_rounded,
    Icons.groups_rounded,
    Icons.shield_rounded,
    Icons.campaign_rounded,
  ];

  void _playPronunciation(BuildContext context, VocabWord word) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Pronouncing "${word.word}" ${word.phonetic}'),
        backgroundColor: AppTheme.vibrantPurple,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final allWords = LearningData.allVocabulary;
    final words = _favoritesOnly
        ? allWords
            .where((w) => widget.appState.favoriteWordIds.contains(w.id))
            .toList()
        : allWords;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Vocabulary',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          FilterChip(
            label: const Text('Favorites'),
            selected: _favoritesOnly,
            selectedColor: AppTheme.rosePink,
            labelStyle: TextStyle(
              color: _favoritesOnly ? Colors.white : null,
              fontWeight: FontWeight.w600,
            ),
            onSelected: (val) => setState(() => _favoritesOnly = val),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: words.isEmpty
          ? const Center(
              child: Text('No favorite words yet. Tap the heart icon to save!'),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: words.length,
              separatorBuilder: (_, __) => const SizedBox(height: 14),
              itemBuilder: (context, index) {
                final word = words[index];
                final isFav =
                    widget.appState.favoriteWordIds.contains(word.id);
                final icon = _wordIcons[index % _wordIcons.length];
                final gradient = index.isEven
                    ? AppTheme.bluePurpleGradient
                    : AppTheme.purplePinkGradient;

                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            GradientIconBadge(
                              icon: icon,
                              gradient: gradient,
                              size: 52,
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    word.word,
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      Text(
                                        word.phonetic,
                                        style: const TextStyle(
                                          color: AppTheme.vibrantPurple,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        '• ${word.partOfSpeech}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: () =>
                                  _playPronunciation(context, word),
                              icon: const Icon(
                                Icons.volume_up_rounded,
                                color: AppTheme.royalBlue,
                              ),
                              tooltip: 'Pronounce',
                            ),
                            IconButton(
                              onPressed: () =>
                                  widget.appState.toggleFavoriteWord(word.id),
                              icon: Icon(
                                isFav
                                    ? Icons.favorite_rounded
                                    : Icons.favorite_border_rounded,
                                color: isFav ? AppTheme.rosePink : Colors.grey,
                              ),
                              tooltip: 'Favorite',
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          word.definition,
                          style: const TextStyle(fontSize: 15),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '"${word.example}"',
                          style: TextStyle(
                            fontStyle: FontStyle.italic,
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

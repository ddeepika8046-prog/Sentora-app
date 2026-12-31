import 'package:flutter/material.dart';
import '../data/learning_data.dart';
import '../models/learning_models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/gradient_widgets.dart';
import 'lesson_detail_screen.dart';

enum SearchCategory { all, vocabulary, grammar, lessons, sentences }

class SearchScreen extends StatefulWidget {
  final AppState appState;

  const SearchScreen({super.key, required this.appState});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  SearchCategory _selectedCategory = SearchCategory.all;
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = _query.trim().toLowerCase();

    final matchingLessons = LearningData.lessons.where((l) {
      if (q.isEmpty) return true;
      return l.title.toLowerCase().contains(q) ||
          l.subtitle.toLowerCase().contains(q) ||
          l.level.toLowerCase().contains(q);
    }).toList();

    final matchingVocab = LearningData.allVocabulary.where((v) {
      if (q.isEmpty) return true;
      return v.word.toLowerCase().contains(q) ||
          v.definition.toLowerCase().contains(q) ||
          v.partOfSpeech.toLowerCase().contains(q);
    }).toList();

    final matchingGrammar = LearningData.lessons.where((l) {
      if (q.isEmpty) return true;
      return l.grammarTip.title.toLowerCase().contains(q) ||
          l.grammarTip.rule.toLowerCase().contains(q);
    }).toList();

    final matchingSentences = <Map<String, String>>[
      for (final v in LearningData.allVocabulary)
        if (q.isEmpty ||
            v.example.toLowerCase().contains(q) ||
            v.word.toLowerCase().contains(q))
          {'sentence': v.example, 'source': 'Vocabulary • ${v.word}'},
      for (final l in LearningData.lessons)
        if (q.isEmpty ||
            l.grammarTip.example.toLowerCase().contains(q) ||
            l.grammarTip.title.toLowerCase().contains(q))
          {
            'sentence': l.grammarTip.example,
            'source': 'Grammar • ${l.grammarTip.title}',
          },
    ];

    final showLessons = _selectedCategory == SearchCategory.all ||
        _selectedCategory == SearchCategory.lessons;
    final showVocab = _selectedCategory == SearchCategory.all ||
        _selectedCategory == SearchCategory.vocabulary;
    final showGrammar = _selectedCategory == SearchCategory.all ||
        _selectedCategory == SearchCategory.grammar;
    final showSentences = _selectedCategory == SearchCategory.all ||
        _selectedCategory == SearchCategory.sentences;

    final hasResults = (showLessons && matchingLessons.isNotEmpty) ||
        (showVocab && matchingVocab.isNotEmpty) ||
        (showGrammar && matchingGrammar.isNotEmpty) ||
        (showSentences && matchingSentences.isNotEmpty);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Search',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: TextField(
              controller: _controller,
              autofocus: true,
              onChanged: (val) => setState(() => _query = val),
              decoration: InputDecoration(
                hintText: 'Search grammar, vocabulary, lessons, sentences...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: () {
                          _controller.clear();
                          setState(() => _query = '');
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                _buildFilterChip('All', SearchCategory.all),
                _buildFilterChip('Vocabulary', SearchCategory.vocabulary),
                _buildFilterChip('Grammar', SearchCategory.grammar),
                _buildFilterChip('Lessons', SearchCategory.lessons),
                _buildFilterChip('Sentences', SearchCategory.sentences),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: !hasResults
                ? Center(
                    child: Text(
                      'No results found for "$_query"',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      if (showLessons && matchingLessons.isNotEmpty) ...[
                        _sectionTitle('Lessons'),
                        ...matchingLessons.map(
                          (lesson) => _lessonCard(context, lesson),
                        ),
                        const SizedBox(height: 16),
                      ],
                      if (showVocab && matchingVocab.isNotEmpty) ...[
                        _sectionTitle('Vocabulary'),
                        ...matchingVocab.map(_vocabCard),
                        const SizedBox(height: 16),
                      ],
                      if (showGrammar && matchingGrammar.isNotEmpty) ...[
                        _sectionTitle('Grammar'),
                        ...matchingGrammar.map(
                          (lesson) => _grammarCard(context, lesson),
                        ),
                        const SizedBox(height: 16),
                      ],
                      if (showSentences && matchingSentences.isNotEmpty) ...[
                        _sectionTitle('Sentences'),
                        ...matchingSentences.map(_sentenceCard),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, SearchCategory category) {
    final selected = _selectedCategory == category;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        selectedColor: AppTheme.vibrantPurple,
        labelStyle: TextStyle(
          color: selected ? Colors.white : null,
          fontWeight: FontWeight.w600,
        ),
        onSelected: (_) => setState(() => _selectedCategory = category),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        title,
        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _lessonCard(BuildContext context, Lesson lesson) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: const GradientIconBadge(
          icon: Icons.menu_book_rounded,
          gradient: AppTheme.bluePurpleGradient,
          size: 40,
        ),
        title: Text(
          lesson.title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text('${lesson.level} • ${lesson.subtitle}'),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => LessonDetailScreen(
                lesson: lesson,
                appState: widget.appState,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _vocabCard(VocabWord word) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: const GradientIconBadge(
          icon: Icons.style_rounded,
          gradient: AppTheme.purplePinkGradient,
          size: 40,
        ),
        title: Text(
          '${word.word} (${word.phonetic})',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text('${word.partOfSpeech} • ${word.definition}'),
      ),
    );
  }

  Widget _grammarCard(BuildContext context, Lesson lesson) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: const GradientIconBadge(
          icon: Icons.spellcheck_rounded,
          gradient: AppTheme.triColorGradient,
          size: 40,
        ),
        title: Text(
          lesson.grammarTip.title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(lesson.grammarTip.rule),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => LessonDetailScreen(
                lesson: lesson,
                appState: widget.appState,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _sentenceCard(Map<String, String> item) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: const Icon(
          Icons.format_quote_rounded,
          color: AppTheme.rosePink,
          size: 28,
        ),
        title: Text(
          '"${item['sentence']}"',
          style: const TextStyle(fontStyle: FontStyle.italic),
        ),
        subtitle: Text(item['source'] ?? ''),
      ),
    );
  }
}

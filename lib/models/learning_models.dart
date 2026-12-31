class VocabWord {
  final String id;
  final String word;
  final String phonetic;
  final String partOfSpeech;
  final String definition;
  final String example;
  final String level;

  const VocabWord({
    required this.id,
    required this.word,
    required this.phonetic,
    required this.partOfSpeech,
    required this.definition,
    required this.example,
    required this.level,
  });
}

class GrammarTip {
  final String title;
  final String rule;
  final String example;

  const GrammarTip({
    required this.title,
    required this.rule,
    required this.example,
  });
}

class QuizQuestion {
  final String id;
  final String category;
  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String explanation;

  const QuizQuestion({
    required this.id,
    required this.category,
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });
}

class Lesson {
  final String id;
  final String title;
  final String subtitle;
  final String level;
  final int durationMinutes;
  final int xpReward;
  final List<VocabWord> vocabulary;
  final GrammarTip grammarTip;
  final QuizQuestion checkQuestion;

  const Lesson({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.level,
    required this.durationMinutes,
    required this.xpReward,
    required this.vocabulary,
    required this.grammarTip,
    required this.checkQuestion,
  });
}

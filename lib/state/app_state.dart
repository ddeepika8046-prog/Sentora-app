import 'package:flutter/material.dart';

class PersonalNote {
  final String id;
  final String title;
  final String content;

  const PersonalNote({
    required this.id,
    required this.title,
    required this.content,
  });
}

class AppState extends ChangeNotifier {
  int _xp = 120;
  int _streakDays = 4;
  int _dailyGoalMinutes = 10;
  int _minutesCompletedToday = 5;
  int _lastQuizScore = 4;
  int _lastQuizTotal = 5;
  int _quizzesTaken = 1;
  bool _isDarkMode = false;
  bool _notificationsEnabled = true;
  bool _dailyReminderEnabled = true;
  TimeOfDay _reminderTime = const TimeOfDay(hour: 20, minute: 0);

  bool _isAuthenticated = false;
  String _userName = 'Learner';
  String _userEmail = 'learner@sentora.app';
  int _avatarIndex = 0;

  final Set<String> _completedLessonIds = {'lesson_1'};
  final Set<String> _masteredWordIds = {'v1', 'v2'};
  final Set<String> _favoriteWordIds = {'v1'};
  final Set<String> _bookmarkedLessonIds = {'lesson_1'};
  final List<PersonalNote> _notes = [
    const PersonalNote(
      id: 'n1',
      title: 'Present Simple Tip',
      content: 'Use "is" with he/she/it and "are" with you/we/they.',
    ),
  ];

  int get xp => _xp;
  int get streakDays => _streakDays;
  int get dailyGoalMinutes => _dailyGoalMinutes;
  int get minutesCompletedToday => _minutesCompletedToday;
  int get lastQuizScore => _lastQuizScore;
  int get lastQuizTotal => _lastQuizTotal;
  int get quizzesTaken => _quizzesTaken;
  bool get isDarkMode => _isDarkMode;
  bool get notificationsEnabled => _notificationsEnabled;
  bool get dailyReminderEnabled => _dailyReminderEnabled;
  TimeOfDay get reminderTime => _reminderTime;
  bool get isAuthenticated => _isAuthenticated;
  String get userName => _userName;
  String get userEmail => _userEmail;
  int get avatarIndex => _avatarIndex;
  Set<String> get completedLessonIds => Set.unmodifiable(_completedLessonIds);
  Set<String> get masteredWordIds => Set.unmodifiable(_masteredWordIds);
  Set<String> get favoriteWordIds => Set.unmodifiable(_favoriteWordIds);
  Set<String> get bookmarkedLessonIds => Set.unmodifiable(_bookmarkedLessonIds);
  List<PersonalNote> get notes => List.unmodifiable(_notes);

  int get level => (_xp ~/ 100) + 1;
  double get levelProgress => (_xp % 100) / 100.0;
  double get dailyGoalProgress =>
      (_minutesCompletedToday / _dailyGoalMinutes).clamp(0.0, 1.0);

  void login(String email) {
    _isAuthenticated = true;
    _userEmail = email.trim();
    _userName = email.split('@').first;
    notifyListeners();
  }

  void signup(String name, String email) {
    _isAuthenticated = true;
    _userName = name.trim();
    _userEmail = email.trim();
    notifyListeners();
  }

  void loginWithGoogle() {
    _isAuthenticated = true;
    _userName = 'Google Learner';
    _userEmail = 'learner.google@gmail.com';
    notifyListeners();
  }

  void logout() {
    _isAuthenticated = false;
    notifyListeners();
  }

  void updateProfile(String name, String email) {
    _userName = name.trim();
    _userEmail = email.trim();
    notifyListeners();
  }

  void updateAvatarIndex(int index) {
    _avatarIndex = index;
    notifyListeners();
  }

  void toggleDarkMode() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
  }

  void toggleNotifications() {
    _notificationsEnabled = !_notificationsEnabled;
    notifyListeners();
  }

  void toggleDailyReminder() {
    _dailyReminderEnabled = !_dailyReminderEnabled;
    notifyListeners();
  }

  void setReminderTime(TimeOfDay time) {
    _reminderTime = time;
    notifyListeners();
  }

  void setDailyGoal(int minutes) {
    _dailyGoalMinutes = minutes;
    notifyListeners();
  }

  void completeLesson(String lessonId, int xpEarned, int durationMinutes) {
    final isNew = _completedLessonIds.add(lessonId);
    _xp += isNew ? xpEarned : (xpEarned ~/ 2);
    _minutesCompletedToday += durationMinutes;
    notifyListeners();
  }

  void markWordMastered(String wordId) {
    if (_masteredWordIds.add(wordId)) {
      _xp += 10;
      notifyListeners();
    }
  }

  void unmarkWordMastered(String wordId) {
    if (_masteredWordIds.remove(wordId)) {
      notifyListeners();
    }
  }

  void toggleFavoriteWord(String wordId) {
    if (!_favoriteWordIds.add(wordId)) {
      _favoriteWordIds.remove(wordId);
    }
    notifyListeners();
  }

  void toggleBookmarkLesson(String lessonId) {
    if (!_bookmarkedLessonIds.add(lessonId)) {
      _bookmarkedLessonIds.remove(lessonId);
    }
    notifyListeners();
  }

  void addNote(String title, String content) {
    _notes.insert(
      0,
      PersonalNote(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        title: title.trim(),
        content: content.trim(),
      ),
    );
    notifyListeners();
  }

  void updateNote(String id, String title, String content) {
    final index = _notes.indexWhere((n) => n.id == id);
    if (index != -1) {
      _notes[index] = PersonalNote(
        id: id,
        title: title.trim(),
        content: content.trim(),
      );
      notifyListeners();
    }
  }

  void deleteNote(String id) {
    _notes.removeWhere((n) => n.id == id);
    notifyListeners();
  }

  void recordQuizCompletion(int correctAnswers, int totalQuestions) {
    _xp += correctAnswers * 15;
    _minutesCompletedToday += 3;
    _lastQuizScore = correctAnswers;
    _lastQuizTotal = totalQuestions;
    _quizzesTaken += 1;
    if (correctAnswers == totalQuestions) {
      _streakDays += 1;
    }
    notifyListeners();
  }
}

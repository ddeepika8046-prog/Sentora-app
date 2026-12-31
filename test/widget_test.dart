import 'package:flutter_test/flutter_test.dart';
import 'package:sentora/main.dart';
import 'package:sentora/state/app_state.dart';

void main() {
  testWidgets('Sentora app renders home and navigates tabs', (tester) async {
    await tester.pumpWidget(const SentoraApp());

    expect(find.text('Sentora'), findsOneWidget);
    expect(find.text('Welcome back!'), findsOneWidget);

    await tester.tap(find.text('Lessons'));
    await tester.pumpAndSettle();
    expect(find.text('Everyday Greetings'), findsOneWidget);

    await tester.tap(find.text('Cards'));
    await tester.pumpAndSettle();
    expect(find.text('Flashcards'), findsOneWidget);

    await tester.tap(find.text('Quiz'));
    await tester.pumpAndSettle();
    expect(find.text('Daily Quiz'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Preferences'), findsOneWidget);
  });

  test('AppState updates XP and completed lessons', () {
    final state = AppState();
    final initialXp = state.xp;

    state.completeLesson('lesson_2', 35, 7);
    expect(state.xp, initialXp + 35);
    expect(state.completedLessonIds.contains('lesson_2'), isTrue);

    state.markWordMastered('v3');
    expect(state.masteredWordIds.contains('v3'), isTrue);
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nihopop/daily_review.dart';
import 'package:nihopop/lesson.dart';
import 'package:nihopop/main.dart';
import 'package:nihopop/progress.dart';
import 'package:nihopop/study_dashboard.dart';

void main() {
  testWidgets('home dashboard opens the first incomplete lesson without recording progress', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(NihoPopApp(store: ProgressStore(prefs)));
    await tester.tap(find.byTooltip('Study dashboard'));
    await tester.pumpAndSettle();
    expect(find.text('0 of ${lessons.length} lessons completed'), findsOneWidget);
    expect(find.textContaining('unlock daily review'), findsOneWidget);
    await tester.tap(find.text('Start learning'));
    await tester.pumpAndSettle();
    expect(tester.widget<LessonPage>(find.byType(LessonPage)).lesson.id, greetings.id);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Study dashboard'), findsOneWidget);
    expect(prefs.getKeys(), isEmpty);
  });

  testWidgets('refreshes completed lessons, next lesson and due dates after returning', (tester) async {
    SharedPreferences.setMockInitialValues({'completed.${greetings.id}': true});
    final progress = ProgressStore(await SharedPreferences.getInstance());
    await tester.pumpWidget(MaterialApp(home: StudyDashboard(
      progress: progress,
      openLesson: (lesson) async {
        expect(lesson.id, hiraganaVowels.id);
        await progress.record(lesson.id, 0);
      },
      openReview: () async {
        final review = DailyReviewStore(progress);
        await review.record(review.due, []);
      },
    )));
    await tester.tap(find.text('Continue learning'));
    await tester.pumpAndSettle();
    expect(find.text('2 of ${lessons.length} lessons completed'), findsOneWidget);
    expect(find.text('Next lesson: ${hiraganaK.title}'), findsOneWidget);
    expect(find.text('10 questions due'), findsOneWidget);
    await tester.tap(find.text('Open daily review'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Caught up. Next review:'), findsOneWidget);
    expect(find.text('Open daily review'), findsNothing);
  });

  testWidgets('section counts distinguish completed, partial and untouched sections', (tester) async {
    SharedPreferences.setMockInitialValues({
      'completed.${greetings.id}': true,
      'completed.${hiraganaVowels.id}': true,
    });
    final progress = ProgressStore(await SharedPreferences.getInstance());
    await tester.pumpWidget(MaterialApp(home: StudyDashboard(
      progress: progress, openLesson: (_) async {}, openReview: () async {},
    )));
    for (final entry in {'Greetings': 1, 'Basic hiragana': 1, 'Grammar basics': 0}.entries) {
      final title = find.text(entry.key);
      await tester.scrollUntilVisible(title, 160);
      final count = lessons.where((lesson) => lesson.section == entry.key).length;
      expect(find.descendant(
        of: find.ancestor(of: title, matching: find.byType(ListTile)),
        matching: find.text('${entry.value} of $count lessons completed'),
      ), findsOneWidget);
    }
  });

  testWidgets('completed course still offers due review', (tester) async {
    SharedPreferences.setMockInitialValues({for (final l in lessons) 'completed.${l.id}': true});
    final progress = ProgressStore(await SharedPreferences.getInstance());
    await tester.pumpWidget(MaterialApp(home: StudyDashboard(
      progress: progress, openLesson: (_) async {}, openReview: () async {},
    )));
    expect(find.text('You have completed every lesson.'), findsOneWidget);
    expect(find.text('Continue learning'), findsNothing);
    expect(find.text('Open daily review'), findsOneWidget);
  });
}

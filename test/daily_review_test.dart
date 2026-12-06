import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nihopop/daily_review.dart';
import 'package:nihopop/daily_review_page.dart';
import 'package:nihopop/lesson.dart';
import 'package:nihopop/main.dart';
import 'package:nihopop/progress.dart';

Future<ProgressStore> seed({bool complete = true, String? schedule}) async {
  SharedPreferences.setMockInitialValues({
    if (complete) ...{
      'completed.${hiraganaVowels.id}': true,
      'best.${hiraganaVowels.id}': 4,
    },
    'completed.${greetings.id}': true,
    'completed.${grammarStatements.id}': true,
    'grammar-practice.mistakes.v1': ['${grammarStatements.id}:0'],
    'saved-word.v1.vocabulary-people-v1:人': true,
    if (schedule != null) DailyReviewStore.storageKey: schedule,
  });
  return ProgressStore(await SharedPreferences.getInstance());
}

Future<void> tap(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(finder, 180,
        scrollable: find.byType(Scrollable).first, maxScrolls: 60);
  } else {
    await tester.ensureVisible(finder);
  }
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  test('only completed kana and vocabulary enter a unique bounded queue', () async {
    final progress = await seed(complete: false);
    final store = DailyReviewStore(progress);
    expect(store.available, isEmpty);
    await progress.record(hiraganaVowels.id, 3);
    await progress.record(katakanaLessons.first.id, 2);
    await progress.record(vocabularyPeople.id, 2);
    final queue = store.session();
    expect(queue.length, 10);
    expect(queue.map((q) => q.id).toSet().length, 10);
    expect(queue.take(3).map((q) => q.lesson).toSet(),
        {hiraganaVowels, katakanaLessons.first, vocabularyPeople});
  });

  test('calendar schedule persists, grows, caps and resets on mistakes', () async {
    final progress = await seed();
    var now = DateTime(2026, 12, 31, 23, 59);
    var store = DailyReviewStore(progress, clock: () => now);
    final question = store.available.first;
    for (final interval in [1, 3, 7, 14, 30, 30]) {
      await store.record([question], []);
      expect(store.due.any((q) => q.id == question.id), false);
      final expected = reviewDay(now).add(Duration(days: interval));
      expect(store.nextDue, expected);
      final before = progress.preferences.getString(DailyReviewStore.storageKey);
      await store.record([question], []); // Same-day duplicate cannot advance.
      expect(progress.preferences.getString(DailyReviewStore.storageKey), before);
      store = DailyReviewStore(progress, clock: () => now);
      expect(store.nextDue, expected);
      now = DateTime(expected.year, expected.month, expected.day);
      expect(store.due.first.id, question.id); // Scheduled before new questions.
    }
    await store.record([question], [question.exercise]);
    expect(store.nextDue, reviewDay(now).add(const Duration(days: 1)));
    now = now.add(const Duration(days: 1));
    await store.record([question], []);
    expect(store.nextDue, reviewDay(now).add(const Duration(days: 1)));
    expect(progress.best(hiraganaVowels.id), 4);
    expect(progress.preferences.getStringList('grammar-practice.mistakes.v1'),
        ['${grammarStatements.id}:0']);
    expect(progress.preferences.getBool('saved-word.v1.vocabulary-people-v1:人'), true);
  });

  test('invalid and obsolete schedule entries cannot hide eligible questions', () async {
    for (final raw in ['not json', '[]', jsonEncode({
      '${hiraganaVowels.id}:0': {'stage': -1, 'due': 'bad'},
      'removed-v1:0': {'stage': 1, 'due': '2027-01-01T00:00:00.000Z'},
    })]) {
      final progress = await seed(schedule: raw);
      final store = DailyReviewStore(progress);
      expect(store.due.length, 10);
      await store.record(store.session(), []);
      expect(jsonDecode(progress.preferences.getString(DailyReviewStore.storageKey)!),
          isNot(contains('removed-v1:0')));
    }
  });

  testWidgets('empty review is disabled with guidance', (tester) async {
    final progress = await seed(complete: false);
    await tester.pumpWidget(MaterialApp(home: DailyReviewPage(
      store: DailyReviewStore(progress), onStart: (_) async {},
    )));
    expect(find.textContaining('Complete a hiragana'), findsOneWidget);
    expect(tester.widget<FilledButton>(find.byKey(
        const ValueKey('start-daily-review'))).onPressed, isNull);
  });

  testWidgets('finished review saves dates and reopening shows caught up', (tester) async {
    final progress = await seed();
    await tester.pumpWidget(NihoPopApp(store: progress));
    await tester.tap(find.byTooltip('Daily review'));
    await tester.pumpAndSettle();
    await tap(tester, find.byKey(const ValueKey('start-daily-review')));
    await tap(tester, find.text('Let’s practice'));
    for (var i = 0; i < hiraganaVowels.exercises.length; i++) {
      final q = hiraganaVowels.exercises[i];
      final answer = i == 0 ? (q.answer + 1) % q.choices.length : q.answer;
      await tap(tester, find.widgetWithText(OutlinedButton, q.choices[answer]));
      await tap(tester, find.text('Check answer'));
      await tap(tester, find.text('Continue'));
    }
    expect(find.text('Review dates saved. Lesson scores unchanged.'), findsOneWidget);
    expect(find.text('Review mistakes'), findsNothing);
    await tap(tester, find.text('Back to daily review'));
    expect(find.text('0 questions due'), findsOneWidget);
    expect(find.text('You are caught up!'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Daily review'));
    await tester.pumpAndSettle();
    expect(find.text('0 questions due'), findsOneWidget);
    expect(progress.best(hiraganaVowels.id), 4);
    expect(progress.completed('daily-review-session'), false);
  });

  testWidgets('abandoning review leaves schedule untouched', (tester) async {
    final progress = await seed();
    await tester.pumpWidget(NihoPopApp(store: progress));
    await tester.tap(find.byTooltip('Daily review'));
    await tester.pumpAndSettle();
    await tap(tester, find.byKey(const ValueKey('start-daily-review')));
    await tap(tester, find.text('Let’s practice'));
    await tap(tester, find.widgetWithText(OutlinedButton, 'a'));
    await tap(tester, find.text('Check answer'));
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('10 questions due'), findsOneWidget);
    expect(progress.preferences.getString(DailyReviewStore.storageKey), isNull);
  });

  testWidgets('review controls support large text and short pools', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final progress = await seed(complete: false);
    await progress.record(smallTsu.id, 2);
    List<DailyQuestion>? started;
    await tester.pumpWidget(MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(1.6)),
        child: child!,
      ),
      home: DailyReviewPage(store: DailyReviewStore(progress),
        onStart: (questions) async { started = questions; }),
    ));
    await tap(tester, find.byKey(const ValueKey('start-daily-review')));
    expect(started!.length, smallTsu.exercises.length);
    expect(tester.takeException(), isNull);
  });
}

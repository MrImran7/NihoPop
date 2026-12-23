import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nihopop/reading_input.dart';
import 'package:nihopop/vocabulary_words.dart';

void main() {
  test('accepts full-width kana equivalents but preserves meaningful spelling', () {
    expect(matchesReading('　ミズ ', 'みず'), isTrue);
    expect(matchesReading('ぱん', 'パン'), isTrue);
    for (final pair in [
      ['きよう', 'きょう'], ['みす', 'みず'], ['がこう', 'がっこう'],
      ['たくし', 'タクシー'], ['ひ と', 'ひと'], ['人', 'ひと'],
      ['hito', 'ひと'], ['ﾊﾟﾝ', 'パン'], ['', 'ひと'],
    ]) {
      expect(matchesReading(pair.first, pair.last), isFalse, reason: pair.first);
    }
  });

  test('accepts mixed spelling and kana for the taught word only', () {
    final friend = vocabularyWords.firstWhere((w) => w.japanese == '友達');
    for (final spelling in ['友達', '友だち', 'トモダチ']) {
      expect(matchesWord(spelling, friend), isTrue);
    }
    expect(matchesWord('先生', friend), isFalse);
  });

  testWidgets('requires committed input, shows corrections and scores each word once', (tester) async {
    final words = vocabularyWords.take(2).toList();
    await tester.pumpWidget(MaterialApp(home: ReadingInputPage(words: words)));
    final field = find.byType(TextField);
    final check = find.widgetWithText(FilledButton, 'Check reading');
    expect(tester.widget<FilledButton>(check).onPressed, isNull);
    final controller = tester.widget<TextField>(field).controller!;
    controller.value = const TextEditingValue(text: 'ひと', composing: TextRange(start: 0, end: 2));
    await tester.pump();
    expect(tester.widget<FilledButton>(check).onPressed, isNull);
    await tester.enterText(field, 'ヒト');
    await tester.pump();
    await tester.tap(check);
    await tester.pumpAndSettle();
    expect(find.text('Correct: ${words.first.label}'), findsOneWidget);
    await tester.tap(find.text('Next word'));
    await tester.pumpAndSettle();
    expect(controller.text, isEmpty);
    await tester.enterText(field, 'ひと');
    await tester.pump();
    await tester.tap(check);
    await tester.pumpAndSettle();
    expect(find.text('Expected: ${words.last.label}'), findsOneWidget);
    await tester.tap(find.text('Finish'));
    await tester.pumpAndSettle();
    expect(find.text('1 of 2 correct'), findsOneWidget);
    await tester.tap(find.text('Retry missed words'));
    await tester.pumpAndSettle();
    expect(find.text('Word 1 of 1'), findsOneWidget);
    expect(find.text(words.last.meaning), findsOneWidget);
    expect(controller.text, isEmpty);
    for (final answer in ['ちがう', words.last.reading]) {
      await tester.enterText(field, answer);
      await tester.pump();
      await tester.tap(check);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Finish'));
      await tester.pumpAndSettle();
      expect(find.text('First attempt: 1 of 2 correct'), findsOneWidget);
      if (answer != words.last.reading) {
        await tester.tap(find.text('Retry missed words'));
        await tester.pumpAndSettle();
      }
    }
    expect(find.text('1 of 1 correct'), findsOneWidget);
    expect(find.text('Retry missed words'), findsNothing);
  });
}

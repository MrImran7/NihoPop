import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:nihopop/progress_backup_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nihopop/daily_review.dart';
import 'package:nihopop/grammar_practice.dart';
import 'package:nihopop/lesson.dart';
import 'package:nihopop/progress_backup.dart';
import 'package:nihopop/vocabulary_words.dart';

void main() {
  test('restore replaces all study data but preserves unrelated preferences', () async {
    final initial = {
      'completed.${hiraganaVowels.id}': true,
      'best.${hiraganaVowels.id}': 2,
      'saved-word.v1.${vocabularyWords.first.id}': true,
      GrammarPracticeStore.storageKey: ['${grammarLessons.first.id}:0'],
      DailyReviewStore.storageKey: jsonEncode({
        '${hiraganaVowels.id}:0': {'stage': 1, 'due': DateTime.utc(2026).toIso8601String()},
      }),
    };
    SharedPreferences.setMockInitialValues(initial);
    final prefs = await SharedPreferences.getInstance();
    final backup = ProgressBackup(prefs);
    final text = backup.exportText();
    await prefs.clear();
    await prefs.setBool('completed.${greetings.id}', true);
    await prefs.setString('unrelated', 'keep');
    expect(ProgressBackup.backupCounts(text), {
      'Completed lessons': 1, 'Recorded best scores': 1, 'Saved words': 1,
      'Grammar mistakes': 1, 'Scheduled questions': 1,
    });
    await backup.restore(text);
    expect(prefs.get('unrelated'), 'keep');
    expect(prefs.containsKey('completed.${greetings.id}'), isFalse);
    for (final e in initial.entries) {
      expect(prefs.get(e.key), e.value);
    }
  });

  testWidgets('empty restore previews the loss and waits for confirmation', (tester) async {
    final key = 'completed.${greetings.id}';
    SharedPreferences.setMockInitialValues({key: true});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(MaterialApp(home: ProgressBackupPage(backup: ProgressBackup(prefs))));
    await tester.enterText(find.byType(TextField), '{"app":"NihoPop","version":1,"progress":{}}');
    Future<void> preview() async {
      await tester.tap(find.text('Restore backup'));
      await tester.pumpAndSettle();
      expect(find.text('Completed lessons: 1 → 0'), findsOneWidget);
      expect(find.textContaining('clears your current progress'), findsOneWidget);
      expect(prefs.getBool(key), isTrue);
    }
    await preview();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    await preview();
    await tester.tap(find.text('Replace progress'));
    await tester.pumpAndSettle();
    expect(prefs.containsKey(key), isFalse);
    expect(find.text('Progress restored.'), findsOneWidget);
    final undo = find.text('Undo last restore');
    await tester.ensureVisible(undo);
    await tester.tap(undo);
    await tester.pumpAndSettle();
    expect(prefs.getBool(key), isTrue);
    expect(undo, findsNothing);
    expect(find.text('Previous progress restored.'), findsOneWidget);
  });

  test('malformed, newer and out-of-range backups leave existing progress intact', () async {
    final key = 'best.${greetings.id}';
    SharedPreferences.setMockInitialValues({key: 2});
    final prefs = await SharedPreferences.getInstance();
    for (final text in [
      'broken', '{"app":"NihoPop","version":2,"progress":{}}',
      for (final invalid in [{key: 999}, {'other': true},
        {DailyReviewStore.storageKey: '[]'}])
        jsonEncode({'app': 'NihoPop', 'version': 1, 'progress': invalid}),
    ]) {
      await expectLater(ProgressBackup(prefs).restore(text), throwsFormatException);
      expect(prefs.getKeys(), {key});
      expect(prefs.getInt(key), 2);
    }
  });
}

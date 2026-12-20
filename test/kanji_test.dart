import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nihopop/lesson.dart';
import 'package:nihopop/progress.dart';
import 'package:nihopop/daily_review.dart';
import 'package:nihopop/progress_backup.dart';

void main() {
  test('restoring kanji progress preserves the score and next review date', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final store = ProgressStore(prefs);
    final lesson = kanjiLessons.first;
    DailyReviewStore review() => DailyReviewStore(store, clock: () => DateTime(2026, 12, 20));
    expect(review().session(group: DailyReviewGroup.kanji), isEmpty);
    await store.record(lesson.id, 8);
    final questions = review().session(group: DailyReviewGroup.kanji);
    expect(questions.map((q) => q.lesson).toSet(), {lesson});
    expect(questions.length, lesson.exercises.length);
    await review().record(questions, []);
    final backup = ProgressBackup(prefs);
    final text = backup.exportText();
    await prefs.clear();
    await backup.restore(text);
    expect(store.best(lesson.id), 8);
    expect(store.completed(lesson.id), isTrue);
    expect(review().dueFor(DailyReviewGroup.kanji), isEmpty);
    expect(review().nextDueFor(DailyReviewGroup.kanji), DateTime.utc(2026, 12, 21));
  });
}

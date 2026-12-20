import 'dart:convert';
import 'lesson.dart';
import 'progress.dart';

enum DailyReviewGroup {
  all('All'), hiragana('Hiragana'), katakana('Katakana'), vocabulary('Vocabulary'), kanji('Kanji');
  final String label;
  const DailyReviewGroup(this.label);

  bool includes(Lesson lesson) {
    switch (this) {
      case DailyReviewGroup.all: return true;
      case DailyReviewGroup.hiragana: return lesson.id.startsWith('hiragana-');
      case DailyReviewGroup.katakana: return lesson.id.startsWith('katakana-');
      case DailyReviewGroup.kanji: return lesson.section == kanjiSection;
      case DailyReviewGroup.vocabulary: return lesson.section == 'Vocabulary basics';
    }
  }
}

class DailyQuestion {
  final Lesson lesson;
  final int index;
  const DailyQuestion(this.lesson, this.index);
  String get id => '${lesson.id}:$index';
  Exercise get exercise => lesson.exercises[index];
}

// UTC is used only as a calendar-date container, avoiding DST arithmetic.
DateTime reviewDay(DateTime date) => DateTime.utc(date.year, date.month, date.day);

class ReviewSchedule {
  final int stage;
  final DateTime due;
  const ReviewSchedule(this.stage, this.due);
}

class DailyReviewStore {
  static const storageKey = 'daily-review.schedule.v1';
  static const intervals = [1, 3, 7, 14, 30];
  final ProgressStore progress;
  final DateTime Function() clock;
  late Map<String, ReviewSchedule> _schedule;
  DailyReviewStore(this.progress, {DateTime Function()? clock})
      : clock = clock ?? DateTime.now {
    _schedule = _read();
  }

  List<DailyQuestion> get available => [
    for (final lesson in lessons)
      if (lesson != greetings && lesson.section != 'Grammar basics' &&
          progress.completed(lesson.id))
        for (var i = 0; i < lesson.exercises.length; i++)
          DailyQuestion(lesson, i),
  ];

  Map<String, ReviewSchedule> _read() {
    final result = <String, ReviewSchedule>{};
    final raw = progress.preferences.getString(storageKey);
    if (raw == null) return result;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return result;
      for (final entry in decoded.entries) {
        final value = entry.value;
        if (value is! Map<String, dynamic>) continue;
        final stage = value['stage'];
        final date = value['due'];
        if (stage is! int || stage < 0 || stage > intervals.length ||
            date is! String) continue;
        final due = DateTime.tryParse(date);
        if (due == null || due.toIso8601String() != date) continue;
        result[entry.key] = ReviewSchedule(stage, reviewDay(due));
      }
    } on FormatException {
      return result;
    }
    return result;
  }

  List<DailyQuestion> get due {
    final today = reviewDay(clock());
    final eligible = available;
    final scheduled = eligible.where((q) =>
        _schedule.containsKey(q.id) && !_schedule[q.id]!.due.isAfter(today)).toList()
      ..sort((a, b) {
        final order = _schedule[a.id]!.due.compareTo(_schedule[b.id]!.due);
        return order == 0 ? a.id.compareTo(b.id) : order;
      });
    // Interleave new questions so a large kana lesson cannot monopolise the queue.
    final groups = <String, List<DailyQuestion>>{};
    for (final q in eligible.where((q) => !_schedule.containsKey(q.id))) {
      groups.putIfAbsent(q.lesson.id, () => []).add(q);
    }
    final fresh = <DailyQuestion>[];
    for (var i = 0; groups.values.any((g) => i < g.length); i++) {
      for (final group in groups.values) {
        if (i < group.length) fresh.add(group[i]);
      }
    }
    return [...scheduled, ...fresh];
  }

  List<DailyQuestion> dueFor(DailyReviewGroup group) =>
      due.where((q) => group.includes(q.lesson)).toList();

  List<DailyQuestion> session({DailyReviewGroup group = DailyReviewGroup.all}) =>
      dueFor(group).take(10).toList();

  DateTime? get nextDue => nextDueFor(DailyReviewGroup.all);

  DateTime? nextDueFor(DailyReviewGroup group) {
    final dates = available.where((q) => group.includes(q.lesson)).map((q) => _schedule[q.id]?.due)
        .whereType<DateTime>().where((d) => d.isAfter(reviewDay(clock()))).toList()
      ..sort();
    return dates.isEmpty ? null : dates.first;
  }

  Future<void> record(List<DailyQuestion> questions, List<Exercise> missed) async {
    final today = reviewDay(clock());
    final valid = available.map((q) => q.id).toSet();
    final updated = <String, ReviewSchedule>{
      for (final entry in _schedule.entries)
        if (valid.contains(entry.key)) entry.key: entry.value,
    };
    for (final q in questions) {
      if (!valid.contains(q.id)) continue;
      final previous = _schedule[q.id];
      // Completed questions cannot advance twice on the same local date.
      if (previous != null && previous.due.isAfter(today)) continue;
      final wrong = missed.contains(q.exercise);
      final previousStage = previous?.stage ?? 0;
      final stage = wrong ? 0 : previousStage < intervals.length ? previousStage + 1 : intervals.length;
      final days = wrong ? 1 : intervals[stage - 1];
      updated[q.id] = ReviewSchedule(stage, today.add(Duration(days: days)));
    }
    final encoded = jsonEncode({
      for (final entry in updated.entries)
        entry.key: {'stage': entry.value.stage, 'due': entry.value.due.toIso8601String()},
    });
    if (!await progress.preferences.setString(storageKey, encoded)) {
      throw StateError('Could not save daily review');
    }
    _schedule = updated;
  }
}

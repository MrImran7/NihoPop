import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'daily_review.dart';
import 'grammar_practice.dart';
import 'lesson.dart';
import 'vocabulary_words.dart';

class ProgressBackup {
  final SharedPreferences prefs;
  ProgressBackup(this.prefs);

  static final _scores = {for (final l in lessons) 'best.${l.id}': l.exercises.length};
  static final _flags = {
    for (final l in lessons) 'completed.${l.id}',
    for (final w in vocabularyWords) 'saved-word.v1.${w.id}',
  };
  static final _grammar = {
    for (final l in grammarLessons)
      for (var i = 0; i < l.exercises.length; i++) '${l.id}:$i',
  };
  static final _review = {
    for (final l in lessons)
      if (l != greetings && l.section != 'Grammar basics')
        for (var i = 0; i < l.exercises.length; i++) '${l.id}:$i',
  };
  static final _keys = {..._scores.keys, ..._flags,
    GrammarPracticeStore.storageKey, DailyReviewStore.storageKey};

  Map<String, Object?> _snapshot() => {
    for (final key in prefs.getKeys().intersection(_keys)) key:
      key == GrammarPracticeStore.storageKey ? prefs.getStringList(key) : prefs.get(key),
  };

  String exportText() => jsonEncode({'app': 'NihoPop', 'version': 1, 'progress': _snapshot()});

  static Never _invalid() => throw const FormatException('Invalid or unsupported NihoPop backup.');

  static Map<String, Object?> _parse(String text) {
    if (text.length > 1000000) _invalid();
    final doc = jsonDecode(text);
    if (doc is! Map || doc['app'] != 'NihoPop' || doc['version'] is! int ||
        doc['version'] != 1) _invalid();
    final data = doc['progress'];
    if (data is! Map<String, dynamic>) _invalid();
    final result = <String, Object?>{};
    for (final e in data.entries) {
      final k = e.key;
      final v = e.value;
      if (_flags.contains(k) && v is bool) {
        result[k] = v;
      } else if (_scores.containsKey(k) && v is int && v >= 0 && v <= _scores[k]!) {
        result[k] = v;
      } else if (k == GrammarPracticeStore.storageKey && v is List &&
          v.every((id) => _grammar.contains(id))) {
        result[k] = v.cast<String>();
      } else if (k == DailyReviewStore.storageKey && v is String) {
        final schedule = jsonDecode(v);
        if (schedule is! Map<String, dynamic>) _invalid();
        for (final row in schedule.entries) {
          final item = row.value;
          if (!_review.contains(row.key) || item is! Map) _invalid();
          final stage = item['stage'];
          final due = item['due'];
          if (stage is! int || stage < 0 || stage > DailyReviewStore.intervals.length ||
              due is! String || DateTime.tryParse(due)?.toIso8601String() != due) _invalid();
        }
        result[k] = v;
      } else {
        _invalid();
      }
    }
    return result;
  }

  static Map<String, int> _counts(Map<String, Object?> data) {
    int flags(String prefix) => data.entries.where((entry) =>
      entry.key.startsWith(prefix) && entry.value == true).length;
    final schedule = data[DailyReviewStore.storageKey] as String?;
    return {
      'Completed lessons': flags('completed.'),
      'Recorded best scores': data.keys.where(_scores.containsKey).length,
      'Saved words': flags('saved-word.v1.'),
      'Grammar mistakes': (data[GrammarPracticeStore.storageKey] as List<String>?)?.toSet().length ?? 0,
      'Scheduled questions': schedule == null ? 0 : (jsonDecode(schedule) as Map).length,
    };
  }

  Map<String, int> get currentCounts => _counts(_snapshot());
  static Map<String, int> backupCounts(String text) => _counts(_parse(text));

  Future<void> _replace(Map<String, Object?> data) async {
    for (final key in {...prefs.getKeys().intersection(_keys), ...data.keys}) {
      final v = data[key];
      final ok = v == null ? await prefs.remove(key)
          : v is int ? await prefs.setInt(key, v)
          : v is bool ? await prefs.setBool(key, v)
          : v is String ? await prefs.setString(key, v)
          : await prefs.setStringList(key, v as List<String>);
      if (!ok) throw StateError('Could not save progress');
    }
  }

  Future<void> restore(String text) async {
    final data = _parse(text);
    final before = _snapshot();
    try {
      await _replace(data);
    } catch (_) {
      await prefs.reload();
      await _replace(before);
      rethrow;
    }
  }
}

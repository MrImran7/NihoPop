import 'dart:async';
import 'package:flutter/material.dart';
import 'daily_review.dart';

class DailyReviewPage extends StatefulWidget {
  final DailyReviewStore store;
  final Future<void> Function(List<DailyQuestion>) onStart;
  const DailyReviewPage({super.key, required this.store, required this.onStart});

  @override
  State<DailyReviewPage> createState() => _DailyReviewPageState();
}

class _DailyReviewPageState extends State<DailyReviewPage>
    with WidgetsBindingObserver {
  bool opening = false;
  Timer? dateTimer;
  late DateTime displayedDay;

  void refreshDate({bool force = false}) {
    final today = reviewDay(widget.store.clock());
    if (mounted && (force || today != displayedDay)) {
      setState(() { displayedDay = today; });
    }
  }

  void watchDate() {
    dateTimer?.cancel();
    dateTimer = Timer.periodic(const Duration(minutes: 1), (_) => refreshDate());
  }
  DailyReviewGroup group = DailyReviewGroup.all;
  @override
  void initState() {
    super.initState();
    displayedDay = reviewDay(widget.store.clock());
    WidgetsBinding.instance.addObserver(this);
    watchDate();
  }
  @override
  void dispose() {
    dateTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      refreshDate(force: true);
      watchDate();
    } else {
      dateTimer?.cancel();
    }
  }

  Future<void> start() async {
    if (opening) return;
    final questions = widget.store.session(group: group);
    if (questions.isEmpty) {
      setState(() {});
      return;
    }
    setState(() { opening = true; });
    try {
      await widget.onStart(questions);
    } finally {
      if (mounted) setState(() { opening = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final count = widget.store.dueFor(group).length;
    final next = widget.store.nextDueFor(group);
    final hasLessons = widget.store.available.any((q) => group.includes(q.lesson));
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daily review'),
        actions: [
          IconButton(
            tooltip: 'Refresh review dates',
            onPressed: opening ? null : () => refreshDate(force: true),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final option in DailyReviewGroup.values)
                ChoiceChip(
                  key: ValueKey('daily-group-${option.name}'),
                  label: Text(option.label),
                  selected: group == option,
                  onSelected: opening ? null : (_) => setState(() { group = option; }),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text('$count questions due',
              style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 16),
          const Text('Review kana, vocabulary and kanji from lessons you have completed. '
              'Each session has up to 10 questions. New questions are due immediately.'),
          const SizedBox(height: 16),
          if (!hasLessons)
            Text(group == DailyReviewGroup.all
                ? 'Complete a hiragana, katakana, vocabulary or kanji lesson to unlock daily review.'
                : 'Complete a ${group.label.toLowerCase()} lesson to unlock this review group.')
          else if (count == 0) ...[
            Text(group == DailyReviewGroup.all ? 'You are caught up!' : 'You are caught up in ${group.label}!'),
            if (next != null)
              Text('Next review: ${next.year}-${next.month.toString().padLeft(2, '0')}-${next.day.toString().padLeft(2, '0')}.'),
          ],
          const SizedBox(height: 20),
          FilledButton(
            key: const ValueKey('start-daily-review'),
            onPressed: count == 0 || opening ? null : start,
            child: Text('Review ${count < 10 ? count : 10} questions'),
          ),
          const SizedBox(height: 16),
          const Text('Your group stays selected while this page is open. '
              'Reopening shows All. Other groups keep their review dates.'),
          const SizedBox(height: 24),
          const Text('Correct answers return after 1, 3, 7, 14 and then 30 days. '
              'A missed answer starts again tomorrow. Dates follow your device calendar.'),
          const SizedBox(height: 16),
          const Text('Finish a session to save its review dates. Leaving early changes nothing. '
              'Lesson scores, saved words and grammar practice are kept separately. '
              'Uninstalling or clearing app data removes the review schedule.'),
        ],
      )),
    );
  }
}

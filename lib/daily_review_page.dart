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
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }
  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) setState(() {});
  }

  Future<void> start() async {
    if (opening) return;
    final questions = widget.store.session();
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
    final count = widget.store.due.length;
    final next = widget.store.nextDue;
    final hasLessons = widget.store.available.isNotEmpty;
    return Scaffold(
      appBar: AppBar(title: const Text('Daily review')),
      body: SafeArea(child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text('$count questions due',
              style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 16),
          const Text('Review kana and vocabulary from lessons you have completed. '
              'Each session has up to 10 questions. New questions are due immediately.'),
          const SizedBox(height: 16),
          if (!hasLessons)
            const Text('Complete a hiragana, katakana or vocabulary lesson to unlock daily review.')
          else if (count == 0) ...[
            const Text('You are caught up!'),
            if (next != null)
              Text('Next review: ${next.year}-${next.month.toString().padLeft(2, '0')}-${next.day.toString().padLeft(2, '0')}.'),
          ],
          const SizedBox(height: 20),
          FilledButton(
            key: const ValueKey('start-daily-review'),
            onPressed: count == 0 || opening ? null : start,
            child: Text('Review ${count < 10 ? count : 10} questions'),
          ),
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

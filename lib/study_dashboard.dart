import 'package:flutter/material.dart';
import 'daily_review.dart';
import 'lesson.dart';
import 'progress.dart';
import 'grammar_practice.dart';
import 'progress_backup.dart';
import 'progress_backup_page.dart';

class StudyDashboard extends StatefulWidget {
  final ProgressStore progress;
  final Future<void> Function(Lesson) openLesson;
  final Future<void> Function() openReview;
  final Future<void> Function()? openGrammar;
  const StudyDashboard({super.key, required this.progress,
    this.openGrammar, required this.openLesson, required this.openReview});

  @override
  State<StudyDashboard> createState() => _StudyDashboardState();
}

class _StudyDashboardState extends State<StudyDashboard> with WidgetsBindingObserver {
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

  Future<void> visit(Future<void> Function() action) async {
    if (opening) return;
    setState(() { opening = true; });
    try {
      await action();
    } finally {
      if (mounted) setState(() { opening = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final remaining = lessons.where((l) => !widget.progress.completed(l.id)).toList();
    final completed = lessons.length - remaining.length;
    final review = DailyReviewStore(widget.progress);
    final due = review.due.length;
    final nextDate = due == 0 ? review.nextDue : null;
    final mistakes = GrammarPracticeStore(widget.progress).mistakes.length;
    final practise = lessons.reduce((a, b) =>
        widget.progress.best(a.id) * b.exercises.length <=
        widget.progress.best(b.id) * a.exercises.length ? a : b);
    final String suggestion;
    final Future<void> Function() action;
    if (due > 0) {
      suggestion = 'Review due questions';
      action = widget.openReview;
    } else if (mistakes > 0 && widget.openGrammar != null) {
      suggestion = 'Practise saved grammar mistakes';
      action = widget.openGrammar!;
    } else if (remaining.isNotEmpty) {
      suggestion = completed == 0 ? 'Begin with greetings' : 'Study: ${remaining.first.title}';
      action = () => widget.openLesson(remaining.first);
    } else {
      suggestion = 'Revisit: ${practise.title}';
      action = () => widget.openLesson(practise);
    }
    final sections = <String, List<Lesson>>{};
    for (final lesson in lessons) {
      (sections[lesson.section] ??= []).add(lesson);
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Study dashboard'), actions: [
        IconButton(tooltip: 'Progress backup', icon: const Icon(Icons.settings_backup_restore),
          onPressed: opening ? null : () => visit(() async {
            await Navigator.of(context).push(MaterialPageRoute<void>(
              builder: (_) => ProgressBackupPage(backup: ProgressBackup(widget.progress.preferences)),
            ));
          })),
        IconButton(tooltip: 'Refresh dashboard', icon: const Icon(Icons.refresh),
            onPressed: opening ? null : () => setState(() {})),
      ]),
      body: SafeArea(child: ListView(padding: const EdgeInsets.all(24), children: [
        Text('Suggested for today', style: Theme.of(context).textTheme.headlineSmall),
        OutlinedButton(onPressed: opening ? null : () => visit(action), child: Text(suggestion)),
        const SizedBox(height: 16),
        Text('Course progress', style: Theme.of(context).textTheme.headlineSmall),
        Text('$completed of ${lessons.length} lessons completed'),
        const SizedBox(height: 8),
        LinearProgressIndicator(value: completed / lessons.length),
        const SizedBox(height: 20),
        if (remaining.isEmpty)
          const Text('You have completed every lesson.')
        else ...[
          Text('Next lesson: ${remaining.first.title}'),
          FilledButton(onPressed: opening ? null : () => visit(() => widget.openLesson(remaining.first)),
              child: Text(completed == 0 ? 'Start learning' : 'Continue learning')),
        ],
        const SizedBox(height: 24),
        Text('Daily review', style: Theme.of(context).textTheme.headlineSmall),
        if (due > 0) ...[
          Text('$due ${due == 1 ? "question" : "questions"} due'),
          OutlinedButton(onPressed: opening ? null : () => visit(widget.openReview),
              child: const Text('Open daily review')),
        ] else if (nextDate != null)
          Text('Caught up. Next review: ${MaterialLocalizations.of(context).formatMediumDate(nextDate)}.')
        else
          const Text('Complete a kana, vocabulary or kanji lesson to unlock daily review.'),
        const SizedBox(height: 24),
        Text('Progress by section', style: Theme.of(context).textTheme.headlineSmall),
        for (final section in sections.entries)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(section.key),
            subtitle: Text('${section.value.where((lesson) => widget.progress.completed(lesson.id)).length} of ${section.value.length} lessons completed'),
          ),
      ])),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nihopop/lesson.dart';
import 'package:nihopop/progress.dart';
import 'package:nihopop/study_dashboard.dart';

void main() {
  testWidgets('one recommendation switches from due review to the next lesson', (tester) async {
    SharedPreferences.setMockInitialValues({'completed.${hiraganaVowels.id}': true});
    final prefs = await SharedPreferences.getInstance();
    var reviewed = false;
    Lesson? started;
    await tester.pumpWidget(MaterialApp(home: StudyDashboard(
      progress: ProgressStore(prefs),
      openReview: () async { reviewed = true; },
      openLesson: (lesson) async { started = lesson; },
    )));
    await tester.tap(find.text('Review due questions'));
    await tester.pumpAndSettle();
    expect(reviewed, isTrue);
    expect(started, isNull);
    await prefs.remove('completed.${hiraganaVowels.id}');
    await tester.tap(find.byTooltip('Refresh dashboard'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Begin with greetings'));
    await tester.pumpAndSettle();
    expect(started, greetings);
  });
}

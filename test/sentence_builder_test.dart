import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nihopop/sentence_builder.dart';

void main() {
  testWidgets('edit a sentence, check feedback, finish and reset the score', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SentenceBuilderPage()));
    Future<void> tap(Finder f) async {
      await tester.ensureVisible(f);
      await tester.tap(f);
      await tester.pumpAndSettle();
    }
    final check = find.widgetWithText(FilledButton, 'Check sentence');
    for (var i = 0; i < starterSentences.length; i++) {
      final prompt = starterSentences[i];
      expect(find.text(prompt.english), findsOneWidget);
      expect(tester.widget<FilledButton>(check).onPressed, isNull);
      if (i == 0) {
        await tap(find.byKey(const ValueKey('tile-1')));
        expect(tester.widget<OutlinedButton>(find.byKey(const ValueKey('tile-1'))).onPressed, isNull);
        await tap(find.byKey(const ValueKey('placed-1')));
        expect(find.byKey(const ValueKey('placed-1')), findsNothing);
      }
      final ids = List.generate(prompt.tiles.length, (n) => n);
      for (final id in i == 1 ? ids.reversed : ids) {
        await tap(find.byKey(ValueKey('tile-$id')));
      }
      await tap(check);
      expect(find.text('${i == 1 ? "Expected" : "Correct"}: ${prompt.tiles.join()}。'), findsOneWidget);
      await tap(find.text(i == starterSentences.length - 1 ? 'Finish' : 'Next sentence'));
    }
    expect(find.text('3 of 4 correct'), findsOneWidget);
    await tap(find.text('Practise again'));
    expect(find.text('Sentence 1 of 4'), findsOneWidget);
    expect(tester.widget<FilledButton>(check).onPressed, isNull);
  });
}

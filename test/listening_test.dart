import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nihopop/japanese_speech.dart';
import 'package:nihopop/listening_page.dart';
import 'package:nihopop/vocabulary_words.dart';

class FakeSpeech implements JapaneseSpeech {
  final List<String> readings = [];
  bool slow = false;
  bool fail = false;
  int stops = 0;
  Completer<void>? pending;
  @override
  Future<void> speak(String reading, {bool slow = false}) async {
    readings.add(reading);
    this.slow = slow;
    if (fail) throw StateError('No voice');
    if (pending != null) await pending!.future;
  }
  @override
  Future<void> stop() async { stops++; }
}

Future<void> tapText(WidgetTester tester, String text) async {
  final finder = find.text(text);
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(finder, 160, maxScrolls: 50);
  } else {
    await tester.ensureVisible(finder);
  }
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('repeat only marked words and restore original filtered deck', (tester) async {
    final speech = FakeSpeech();
    final words = vocabularyWords.take(2).toList();
    await tester.pumpWidget(MaterialApp(home: ListeningPage(words: words, speech: speech)));
    expect(find.byKey(const ValueKey('mark-listening-word')), findsNothing);
    await tapText(tester, 'Play');
    await tapText(tester, 'Reveal answer');
    await tapText(tester, 'Practise this word again');
    await tapText(tester, 'Next word');
    await tapText(tester, 'Play');
    await tapText(tester, 'Reveal answer');
    await tapText(tester, 'Finish');
    expect(find.text('1 word marked for more practice.'), findsOneWidget);
    await tapText(tester, 'Repeat marked words');
    expect(find.text('Word 1 of 1'), findsOneWidget);
    expect(find.text(words.first.label), findsNothing);
    await tapText(tester, 'Play');
    expect(speech.readings.last, words.first.reading);
    await tapText(tester, 'Reveal answer');
    expect(tester.widget<FilterChip>(find.byKey(
        const ValueKey('mark-listening-word'))).selected, false);
    await tapText(tester, 'Finish');
    expect(find.text('Repeat marked words'), findsNothing);
    await tapText(tester, 'Practise again');
    expect(find.text('Word 1 of 2'), findsOneWidget);
    expect(find.text(words.first.label), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('unmarking removes repeat option and reopening clears marks', (tester) async {
    final speech = FakeSpeech();
    Widget page() => MaterialApp(home: ListeningPage(
      words: [vocabularyWords.first], speech: speech,
    ));
    await tester.pumpWidget(page());
    await tapText(tester, 'Play');
    await tapText(tester, 'Reveal answer');
    await tapText(tester, 'Practise this word again');
    await tapText(tester, 'Practise this word again');
    await tapText(tester, 'Finish');
    expect(find.text('Repeat marked words'), findsNothing);
    await tapText(tester, 'Practise again');
    await tapText(tester, 'Play');
    await tapText(tester, 'Reveal answer');
    await tapText(tester, 'Practise this word again');
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(page());
    await tapText(tester, 'Play');
    await tapText(tester, 'Reveal answer');
    expect(tester.widget<FilterChip>(find.byKey(
        const ValueKey('mark-listening-word'))).selected, false);
    await tester.pumpWidget(const SizedBox());
  });

  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('listen before reveal, slow replay and completion', (tester) async {
    final speech = FakeSpeech();
    final word = vocabularyWords.first;
    await tester.pumpWidget(MaterialApp(home: ListeningPage(words: [word], speech: speech)));
    expect(speech.readings, isEmpty);
    expect(find.text(word.label), findsNothing);
    expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Reveal answer')).onPressed, isNull);
    await tapText(tester, 'Play slowly');
    expect(speech.readings, [word.reading]);
    expect(speech.slow, true);
    await tapText(tester, 'Reveal answer');
    expect(find.text(word.label), findsOneWidget);
    expect(find.text(word.meaning), findsOneWidget);
    await tapText(tester, 'Finish');
    expect(find.text('Listening practice complete!'), findsOneWidget);
    await tapText(tester, 'Practise again');
    expect(find.text(word.label), findsNothing);
    await tester.pumpWidget(const SizedBox());
    expect(speech.stops, greaterThan(0));
  });

  testWidgets('missing audio explains setup and retry succeeds', (tester) async {
    final speech = FakeSpeech()..fail = true;
    await tester.pumpWidget(MaterialApp(home: ListeningPage(
      words: [vocabularyWords.first], speech: speech,
    )));
    await tapText(tester, 'Play');
    expect(find.textContaining('Japanese audio is unavailable'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Reveal answer'), 160);
    expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Reveal answer')).onPressed, isNull);
    speech.fail = false;
    await tapText(tester, 'Play');
    expect(find.textContaining('Japanese audio is unavailable'), findsNothing);
    await tapText(tester, 'Reveal answer');
    expect(find.text(vocabularyWords.first.label), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('stop and background prevent late playback from unlocking answer', (tester) async {
    final speech = FakeSpeech()..pending = Completer<void>();
    await tester.pumpWidget(MaterialApp(home: ListeningPage(
      words: [vocabularyWords.first], speech: speech,
    )));
    await tapText(tester, 'Play');
    await tapText(tester, 'Stop');
    speech.pending!.complete();
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Reveal answer')).onPressed, isNull);
    speech.pending = Completer<void>();
    await tapText(tester, 'Play');
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    speech.pending!.complete();
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Reveal answer')).onPressed, isNull);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpWidget(const SizedBox());
    expect(speech.stops, greaterThanOrEqualTo(3));
    expect(tester.takeException(), isNull);
  });

  testWidgets('large text and empty listening list remain usable', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final speech = FakeSpeech();
    await tester.pumpWidget(MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(1.6)),
        child: child!,
      ),
      home: ListeningPage(words: [vocabularyWords.first], speech: speech),
    ));
    await tapText(tester, 'Play');
    await tapText(tester, 'Reveal answer');
    await tapText(tester, 'Finish');
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(MaterialApp(home: ListeningPage(words: [], speech: speech)));
    expect(find.textContaining('No words to practise'), findsOneWidget);
    expect(find.text('Play'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('voice discovery timeout cancels late work and allows retry', (tester) async {
    const channel = MethodChannel('flutter_tts');
    final discovery = Completer<dynamic>();
    final calls = <String>[];
    var stalled = true;
    final voices = [
      {'name': 'offline', 'locale': 'ja-JP', 'network_required': false},
    ];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      calls.add(call.method);
      if (call.method == 'getVoices') return stalled ? await discovery.future : voices;
      return 1;
    });
    addTearDown(() => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null));
    final speech = DeviceJapaneseSpeech();
    Object? failure;
    final first = speech.speak('ひと').catchError((Object e) { failure = e; });
    await tester.pump();
    await tester.pump(const Duration(seconds: 21));
    await tester.pump();
    await first;
    expect(failure, isA<TimeoutException>());
    discovery.complete(voices);
    await tester.pump();
    expect(calls, isNot(contains('speak')));
    stalled = false;
    await speech.speak('みず');
    expect(calls.where((c) => c == 'speak').length, 1);
    await speech.stop();
  });

  testWidgets('unresponsive stop is bounded and late setup cannot speak', (tester) async {
    const channel = MethodChannel('flutter_tts');
    final stopped = Completer<dynamic>();
    final calls = <String>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      calls.add(call.method);
      if (call.method == 'stop') return stopped.future;
      return 1;
    });
    addTearDown(() => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null));
    final speech = DeviceJapaneseSpeech();
    final request = speech.speak('ひと');
    await tester.pump();
    var stopFinished = false;
    final stop = speech.stop().then((_) { stopFinished = true; });
    await tester.pump(const Duration(seconds: 3));
    await stop;
    expect(stopFinished, true);
    stopped.complete(1);
    await tester.pump();
    await request;
    expect(calls, isNot(contains('getVoices')));
    expect(calls, isNot(contains('speak')));
  });

  test('device speech selects offline Japanese voice and speaks reading', () async {
    const channel = MethodChannel('flutter_tts');
    final calls = <MethodCall>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      if (call.method == 'getVoices') return [
        {'name': 'online', 'locale': 'ja-JP', 'network_required': true},
        {'name': 'offline', 'locale': 'ja-JP', 'network_required': false},
      ];
      return 1;
    });
    addTearDown(() => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null));
    final speech = DeviceJapaneseSpeech();
    await speech.speak('ひと', slow: true);
    expect(calls.firstWhere((c) => c.method == 'setVoice').arguments['name'], 'offline');
    expect(calls.firstWhere((c) => c.method == 'setSpeechRate').arguments, 0.3);
    final utterance = calls.firstWhere((c) => c.method == 'speak').arguments;
    expect(utterance is Map ? utterance['text'] : utterance, 'ひと');
    await speech.stop();
  });

  test('failed offline voice selection never falls back to another voice', () async {
    const channel = MethodChannel('flutter_tts');
    final calls = <String>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      calls.add(call.method);
      if (call.method == 'getVoices') return [
        {'name': 'offline', 'locale': 'ja-JP', 'network_required': false},
      ];
      if (call.method == 'setVoice') return 0;
      return 1;
    });
    addTearDown(() => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null));
    await expectLater(DeviceJapaneseSpeech().speak('ひと'), throwsStateError);
    expect(calls, isNot(contains('speak')));
  });

  test('device speech refuses network-only voices', () async {
    const channel = MethodChannel('flutter_tts');
    final calls = <String>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      calls.add(call.method);
      if (call.method == 'getVoices') return [
        {'name': 'online', 'locale': 'ja-JP', 'network_required': true},
      ];
      return 1;
    });
    addTearDown(() => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null));
    await expectLater(DeviceJapaneseSpeech().speak('ひと'), throwsStateError);
    expect(calls, isNot(contains('speak')));
  });
}

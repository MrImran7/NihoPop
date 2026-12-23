import 'package:flutter/material.dart';
import 'japanese_speech.dart';
import 'vocabulary_words.dart';

class ListeningPage extends StatefulWidget {
  final List<VocabularyWord> words;
  final JapaneseSpeech? speech;
  ListeningPage({super.key, required List<VocabularyWord> words, this.speech})
      : words = List.unmodifiable(words);
  @override
  State<ListeningPage> createState() => _ListeningPageState();
}

class _ListeningPageState extends State<ListeningPage> with WidgetsBindingObserver {
  JapaneseSpeech? _speech;
  JapaneseSpeech get speech => _speech ??= widget.speech ?? DeviceJapaneseSpeech();
  final scroll = ScrollController();
  late List<VocabularyWord> deck = widget.words;
  final difficult = <VocabularyWord>{};
  int index = 0;
  int generation = 0;
  bool playing = false;
  bool heard = false;
  bool revealed = false;
  bool quiz = false;
  String? selectedMeaning;
  String? error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  void stop() {
    generation++;
    _speech?.stop();
    if (mounted) setState(() { playing = false; });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) stop();
  }

  @override
  void dispose() {
    generation++;
    _speech?.stop();
    WidgetsBinding.instance.removeObserver(this);
    scroll.dispose();
    super.dispose();
  }

  Future<void> play(bool slow) async {
    if (playing) return;
    final request = ++generation;
    setState(() { playing = true; error = null; });
    try {
      await speech.speak(deck[index].reading, slow: slow);
      if (mounted && request == generation) setState(() { heard = true; });
    } catch (_) {
      if (mounted && request == generation) {
        await speech.stop();
        if (mounted && request == generation) setState(() {
          error = 'Japanese audio is unavailable. In Android Settings, find '
              'Text-to-speech output and install Japanese voice data for your engine, '
              'then try Play again. Check media volume if playback is silent. '
              'You can also return to the word bank for reading practice.';
        });
      }
    } finally {
      if (mounted && request == generation) setState(() { playing = false; });
    }
  }

  void advance() {
    stop();
    scroll.jumpTo(0);
    setState(() {
      index++;
      heard = false;
      revealed = false;
      selectedMeaning = null;
      error = null;
    });
  }

  void restart({bool difficultOnly = false}) {
    stop();
    scroll.jumpTo(0);
    setState(() {
      deck = difficultOnly
          ? deck.where(difficult.contains).toList(growable: false)
          : widget.words;
      difficult.clear();
      index = 0;
      heard = false;
      revealed = false;
      selectedMeaning = null;
      error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final finished = index >= deck.length;
    return Scaffold(
      appBar: AppBar(title: const Text('Listening practice'), actions: [
        IconButton(tooltip: quiz ? 'Switch to self-study' : 'Choose meanings after listening',
          icon: Icon(quiz ? Icons.headphones : Icons.quiz_outlined),
          onPressed: playing || finished ? null : () => setState(() { quiz = !quiz; })),
      ]),
      body: SafeArea(child: ListView(
        controller: scroll,
        padding: const EdgeInsets.all(24),
        children: [
          if (deck.isEmpty)
            const Text('No words to practise. Change your word-bank filters.')
          else if (finished) ...[
            const Text('Listening practice complete!', style: TextStyle(fontSize: 28)),
            Text('You reviewed ${deck.length} words.'),
            const Text('This is unscored self-study. Lesson scores and review dates are unchanged.'),
            Text('${difficult.length} ${difficult.length == 1 ? 'word' : 'words'} marked for more practice.'),
            if (difficult.isNotEmpty)
              FilledButton(
                onPressed: () => restart(difficultOnly: true),
                child: const Text('Repeat marked words'),
              ),
            FilledButton(
              onPressed: restart,
              child: const Text('Practise again'),
            ),
          ] else ...[
            Text('Word ${index + 1} of ${deck.length}'),
            const SizedBox(height: 16),
            Text(quiz ? 'Listen, then choose the English meaning.' : 'Listen and recall the English meaning before revealing the answer.'),
            const SizedBox(height: 16),
            Wrap(spacing: 12, runSpacing: 8, children: [
              FilledButton.icon(
                onPressed: playing ? null : () => play(false),
                icon: const Icon(Icons.volume_up),
                label: const Text('Play'),
              ),
              OutlinedButton(
                onPressed: playing ? null : () => play(true),
                child: const Text('Play slowly'),
              ),
              if (playing) OutlinedButton(
                onPressed: stop,
                child: const Text('Stop'),
              ),
            ]),
            if (error != null)
              Semantics(liveRegion: true, child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Text(error!),
              )),
            const SizedBox(height: 20),
            if (revealed) ...[
              Text(deck[index].label,
                  style: Theme.of(context).textTheme.headlineMedium),
              Text(deck[index].meaning,
                  style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 12),
              FilterChip(
                key: const ValueKey('mark-listening-word'),
                label: const Text('Practise this word again'),
                selected: difficult.contains(deck[index]),
                onSelected: playing ? null : (selected) => setState(() {
                  if (selected) {
                    difficult.add(deck[index]);
                  } else {
                    difficult.remove(deck[index]);
                  }
                }),
              ),
              const Text('Mark words to repeat at the end of this session. '
                  'This selection is not saved when you leave.'),

            ],
            if (quiz && heard && !revealed)
              Wrap(spacing: 8, children: [
                for (final meaning in meaningOptions(deck[index]))
                  OutlinedButton(onPressed: playing ? null : () => setState(() {
                    selectedMeaning = meaning;
                    revealed = true;
                    if (meaning != deck[index].meaning) difficult.add(deck[index]);
                  }), child: Text(meaning)),
              ]),
            if (selectedMeaning != null)
              Text(selectedMeaning == deck[index].meaning ? 'Correct meaning.' : 'Added to marked words for another listen.'),
            if (!quiz || revealed)
            FilledButton(
              onPressed: !heard || playing || revealed ? null
                  : () => setState(() { revealed = true; }),
              child: const Text('Reveal answer'),
            ),
            OutlinedButton(
              onPressed: !revealed || playing ? null : advance,
              child: Text(index == deck.length - 1 ? 'Finish' : 'Next word'),
            ),
            const SizedBox(height: 24),
            const Text('Uses a synthetic Japanese voice installed on your device. '
                'Voice quality varies by engine. Audio starts only when you press Play. '
                'This self-study does not change saved progress.'),
          ],
          TextButton(
            onPressed: () { stop(); Navigator.of(context).pop(); },
            child: const Text('Back to word bank'),
          ),
        ],
      )),
    );
  }
}

List<String> meaningOptions(VocabularyWord word) {
  final others = vocabularyWords.where((w) => w.lesson == word.lesson && w.meaning != word.meaning)
      .map((w) => w.meaning).toSet().take(2).toList();
  others.insert(word.id.codeUnits.fold<int>(0, (a, b) => a + b) % (others.length + 1), word.meaning);
  return others;
}

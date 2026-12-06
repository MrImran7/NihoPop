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
  late final JapaneseSpeech speech = widget.speech ?? DeviceJapaneseSpeech();
  final scroll = ScrollController();
  int index = 0;
  int generation = 0;
  bool playing = false;
  bool heard = false;
  bool revealed = false;
  String? error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  void stop() {
    generation++;
    speech.stop();
    if (mounted) setState(() { playing = false; });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) stop();
  }

  @override
  void dispose() {
    generation++;
    speech.stop();
    WidgetsBinding.instance.removeObserver(this);
    scroll.dispose();
    super.dispose();
  }

  Future<void> play(bool slow) async {
    if (playing) return;
    final request = ++generation;
    setState(() { playing = true; error = null; });
    try {
      await speech.speak(widget.words[index].reading, slow: slow);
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
      error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final finished = index >= widget.words.length;
    return Scaffold(
      appBar: AppBar(title: const Text('Listening practice')),
      body: SafeArea(child: ListView(
        controller: scroll,
        padding: const EdgeInsets.all(24),
        children: [
          if (widget.words.isEmpty)
            const Text('No words to practise. Change your word-bank filters.')
          else if (finished) ...[
            const Text('Listening practice complete!', style: TextStyle(fontSize: 28)),
            Text('You reviewed ${widget.words.length} words.'),
            const Text('This is unscored self-study. Lesson scores and review dates are unchanged.'),
            FilledButton(
              onPressed: () {
                scroll.jumpTo(0);
                setState(() { index = 0; heard = false; revealed = false; error = null; });
              },
              child: const Text('Practise again'),
            ),
          ] else ...[
            Text('Word ${index + 1} of ${widget.words.length}'),
            const SizedBox(height: 16),
            const Text('Listen and recall the English meaning before revealing the answer.'),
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
              Text(widget.words[index].label,
                  style: Theme.of(context).textTheme.headlineMedium),
              Text(widget.words[index].meaning,
                  style: Theme.of(context).textTheme.headlineSmall),
            ],
            FilledButton(
              onPressed: !heard || playing || revealed ? null
                  : () => setState(() { revealed = true; }),
              child: const Text('Reveal answer'),
            ),
            OutlinedButton(
              onPressed: !revealed || playing ? null : advance,
              child: Text(index == widget.words.length - 1 ? 'Finish' : 'Next word'),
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

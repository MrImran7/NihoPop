import 'dart:math';
import 'package:flutter/material.dart';

class SentencePrompt {
  final String english;
  final List<String> tiles;
  final String note;
  const SentencePrompt(this.english, this.tiles, this.note);
}

const starterSentences = [
  SentencePrompt('I am a student.', ['わたし', 'は', 'がくせい', 'です'],
      'は marks the topic. End the polite statement with です.'),
  SentencePrompt('This is my book.', ['これ', 'は', 'わたし', 'の', 'ほん', 'です'],
      'わたしのほん means “my book”: the owner comes before の.'),
  SentencePrompt('Is that a school?', ['それ', 'は', 'がっこう', 'です', 'か'],
      'Place か at the end of the polite question.'),
  SentencePrompt('I drink water. (Start with “I”.)', ['わたし', 'は', 'みず', 'を', 'のみます'],
      'を follows the thing you drink; the verb comes last.'),
];

class SentenceBuilderPage extends StatefulWidget {
  const SentenceBuilderPage({super.key});
  @override
  State<SentenceBuilderPage> createState() => _SentenceBuilderPageState();
}

class _SentenceBuilderPageState extends State<SentenceBuilderPage> {
  final random = Random();
  final picked = <int>[];
  late List<int> bank;
  int index = 0;
  int score = 0;
  bool? correct;

  @override
  void initState() {
    super.initState();
    prepare();
  }

  void prepare() {
    picked.clear();
    correct = null;
    if (index == starterSentences.length) return;
    bank = List.generate(starterSentences[index].tiles.length, (i) => i)..shuffle(random);
    if (bank.asMap().entries.every((e) => e.key == e.value)) {
      bank.add(bank.removeAt(0));
    }
  }

  @override
  Widget build(BuildContext context) {
    final done = index == starterSentences.length;
    final prompt = done ? null : starterSentences[index];
    return Scaffold(
      appBar: AppBar(title: const Text('Build sentences')),
      body: SafeArea(child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (prompt == null) ...[
            Text('$score of ${starterSentences.length} correct'),
            const Text('This practice score lasts only for this session.'),
            FilledButton(onPressed: () => setState(() {
              index = 0;
              score = 0;
              prepare();
            }), child: const Text('Practise again')),
            TextButton(onPressed: () => Navigator.pop(context),
                child: const Text('Back to grammar practice')),
          ] else ...[
            Text('Sentence ${index + 1} of ${starterSentences.length}'),
            Text(prompt.english, style: Theme.of(context).textTheme.headlineSmall),
            const Text('Use every tile to build the polite sentence. Tap a placed tile to remove it.'),
            const SizedBox(height: 16),
            const Text('Your sentence'),
            Wrap(spacing: 6, children: [
              for (final id in picked)
                ActionChip(key: ValueKey('placed-$id'), label: Text(prompt.tiles[id]),
                    onPressed: correct != null ? null : () => setState(() => picked.remove(id))),
            ]),
            const Divider(),
            Wrap(spacing: 6, children: [
              for (final id in bank)
                OutlinedButton(key: ValueKey('tile-$id'), child: Text(prompt.tiles[id]),
                    onPressed: correct != null || picked.contains(id) ? null :
                        () => setState(() => picked.add(id))),
            ]),
            if (correct == null)
              FilledButton(onPressed: picked.length != bank.length ? null : () {
                if (correct != null) return;
                setState(() {
                  correct = picked.map((id) => prompt.tiles[id]).join() == prompt.tiles.join();
                  if (correct!) score++;
                });
              }, child: const Text('Check sentence'))
            else ...[
              Semantics(liveRegion: true, child: Text(
                  '${correct! ? "Correct" : "Expected"}: ${prompt.tiles.join()}。')),
              Text(prompt.note),
              FilledButton(onPressed: () => setState(() {
                index++;
                prepare();
              }), child: Text(index == starterSentences.length - 1 ? 'Finish' : 'Next sentence')),
            ],
          ],
        ],
      )),
    );
  }
}

import 'package:flutter/material.dart';
import 'vocabulary_words.dart';

// Compare the taught reading without changing vowel length, voicing or small kana.
String _reading(String value) => String.fromCharCodes(value.trim().runes.map(
    (r) => r >= 0x30a1 && r <= 0x30f6 ? r - 0x60 : r));

bool matchesReading(String input, String expected) =>
    input.trim().isNotEmpty && _reading(input) == _reading(expected);

bool matchesWord(String input, VocabularyWord word) {
  const variants = {'友達': ['友だち'], '子供': ['子ども'], 'ご飯': ['ごはん']};
  return matchesReading(input, word.reading) || input.trim() == word.japanese ||
      (variants[word.japanese]?.contains(input.trim()) ?? false);
}

class ReadingInputPage extends StatefulWidget {
  final List<VocabularyWord> words;
  ReadingInputPage({super.key, required List<VocabularyWord> words})
      : words = List.unmodifiable(words);

  @override
  State<ReadingInputPage> createState() => _ReadingInputPageState();
}

class _ReadingInputPageState extends State<ReadingInputPage> {
  final input = TextEditingController();
  late List<VocabularyWord> round = widget.words;
  final missed = <VocabularyWord>[];
  int? firstScore;
  int index = 0;
  int correct = 0;
  bool? result;

  void check() {
    if (result != null || input.text.trim().isEmpty) return;
    final composing = input.value.composing;
    if (composing.isValid && !composing.isCollapsed) return;
    FocusScope.of(context).unfocus();
    setState(() {
      result = matchesWord(input.text, round[index]);
      if (result!) {
        correct++;
      } else {
        missed.add(round[index]);
      }
    });
  }

  void retryMissed() {
    if (missed.isEmpty || index < round.length) return;
    setState(() {
      firstScore ??= correct;
      round = List.of(missed);
      missed.clear();
      index = 0;
      correct = 0;
      result = null;
      input.clear();
    });
  }

  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final finished = index >= round.length;
    final word = finished ? null : round[index];
    return Scaffold(
      appBar: AppBar(title: const Text('Type readings')),
      body: SafeArea(child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (word == null) ...[
            Text(widget.words.isEmpty ? 'No words match your filters.'
                : '$correct of ${round.length} correct'),
            if (firstScore != null)
              Text('First attempt: $firstScore of ${widget.words.length} correct'),
            if (missed.isNotEmpty)
              FilledButton(onPressed: retryMissed, child: const Text('Retry missed words')),
            const Text('This practice does not change lesson scores or review dates.'),
            TextButton(onPressed: () => Navigator.pop(context),
                child: const Text('Back to word bank')),
          ] else ...[
            if (firstScore != null) const Text('Missed words'),
            Text('Word ${index + 1} of ${round.length}'),
            Text(word.meaning, style: Theme.of(context).textTheme.headlineMedium),
            const Text('Type the taught Japanese word or its kana reading. '
                'Full-width hiragana and katakana are both accepted.'),
            TextField(
              controller: input,
              readOnly: result != null,
              autocorrect: false,
              textInputAction: TextInputAction.done,
              decoration: const InputDecoration(labelText: 'Japanese answer'),
              onSubmitted: (_) => check(),
            ),
            if (result == null)
              ValueListenableBuilder<TextEditingValue>(
                valueListenable: input,
                builder: (_, value, __) => FilledButton(
                  onPressed: value.text.trim().isEmpty ||
                      (value.composing.isValid && !value.composing.isCollapsed)
                      ? null : check,
                  child: const Text('Check reading'),
                ),
              )
            else ...[
              Semantics(liveRegion: true, child: Text(
                  result! ? 'Correct: ${word.label}' : 'Expected: ${word.label}')),
              FilledButton(onPressed: () => setState(() {
                input.clear();
                index++;
                result = null;
              }), child: Text(index + 1 == round.length ? 'Finish' : 'Next word')),
            ],
          ],
        ],
      )),
    );
  }
}

import 'package:flutter_tts/flutter_tts.dart';

abstract class JapaneseSpeech {
  Future<void> speak(String reading, {bool slow = false});
  Future<void> stop();
}

class DeviceJapaneseSpeech implements JapaneseSpeech {
  final FlutterTts _tts = FlutterTts();
  int _generation = 0;

  @override
  Future<void> speak(String reading, {bool slow = false}) async {
    final generation = ++_generation;
    try {
      await _speak(reading, slow, generation).timeout(const Duration(seconds: 20));
    } catch (_) {
      if (generation == _generation) {
        await stop();
        rethrow;
      }
    }
  }

  Future<void> _speak(String reading, bool slow, int generation) async {
    bool cancelled() => generation != _generation;
    await _tts.stop();
    if (cancelled()) return;
    final voices = await _tts.getVoices;
    if (cancelled()) return;
    Map? selected;
    if (voices is List) {
      for (final voice in voices) {
        if (voice is Map &&
            voice['locale'].toString().replaceAll('_', '-').startsWith('ja-') &&
            voice['network_required'].toString() == 'false' &&
            !voice['features'].toString().contains('notInstalled')) {
          selected = voice;
          break;
        }
      }
    }
    if (selected == null) throw StateError('No offline Japanese voice');
    await _tts.setLanguage('ja-JP');
    if (cancelled()) return;
    final voiceResult = await _tts.setVoice({
      'name': selected['name'].toString(),
      'locale': selected['locale'].toString(),
    });
    if (cancelled()) return;
    if (voiceResult != 1) throw StateError('Could not select offline voice');
    await _tts.setSpeechRate(slow ? 0.3 : 0.5);
    if (cancelled()) return;
    await _tts.awaitSpeakCompletion(true);
    if (cancelled()) return;
    final result = await _tts.speak(reading, focus: true);
    if (!cancelled() && result != 1) throw StateError('Playback failed');
  }

  @override
  Future<void> stop() async {
    _generation++;
    try {
      await _tts.stop().timeout(const Duration(seconds: 2));
    } catch (_) {
      // Stopping an absent or failed engine must not block navigation.
    }
  }
}

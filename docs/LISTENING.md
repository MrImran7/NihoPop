# Listening basics

Open Word bank, apply search/topic/saved-word filters, then choose Practise
listening. The deck uses those words, including a one-word filtered result.
Press Play or Play slowly, recall the English meaning, and reveal the answer.
You can replay before or after revealing, then move to the next word.

This is unscored self-study; it does not write lesson progress, bookmarks,
grammar mistakes or daily-review schedules. No microphone or speech recognition
is used. Playback is synthetic, not a native-speaker recording or pitch-accent
assessment. We send the curated kana reading to avoid ambiguous kanji readings.

The Android TTS engine must provide an installed, non-network Japanese voice.
No voice files are bundled. Voice availability and quality vary by device.
If unavailable, install Japanese voice data in Android's Text-to-speech output
settings, return and retry. Installing voice data may require a download.
Only explicit taps start audio; Stop, backgrounding and leaving stop playback.
If silent, check media volume and the output device. Reading exercises remain usable.

## Local setup

Run `python tool/bootstrap.py`, `flutter pub get`, then rebuild the APK.
Bootstrap adds the TTS-service query to new and existing Android manifests and
preserves the Kotlin workaround. Hot reload alone does not install a native plugin.

## Device checks

- Normal and slow playback pronounce the displayed kana reading after reveal.
- Try a saved-word/topic filter and verify the same deck appears.
- Check airplane mode after installing Japanese voice data.
- Check missing voice/disabled engine guidance, then install and retry.
- Stop, Android Back and app backgrounding must silence playback.
- Check wired/Bluetooth output, media volume, large text and small screen.
- Verify lesson scores, daily review and bookmarks remain unchanged.

Dependency: flutter_tts 4.1.0, pinned for the project's existing Android toolchain. Integration reference:
https://pub.dev/packages/flutter_tts

Playback requests, including voice discovery and setup, time out after 20 seconds.
Stopping waits at most two seconds for the engine. A timed-out or cancelled setup
cannot start speech when a late engine response arrives; Play can be retried.

## Repeat difficult words

After revealing an answer, select Practise this word again to mark it; select
again to unmark. The results screen offers Repeat marked words when any remain.
The next pass contains only those words in their original order, with answers
hidden and marks cleared so you can reassess them. Practise again restores the
original filtered deck. Leaving the page discards these session-only marks.
This is separate from Word bank bookmarks and daily-review scheduling.

Device check: mark one of two words, finish, repeat only that word, then use
Practise again to restore both. Check unmarking and leaving/reopening too.

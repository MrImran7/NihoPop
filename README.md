# NihoPop
NihoPop — Learn Japanese. A little Japanese, every day.

Android-only Flutter app for learning Japanese through English. The offline course
has 105 lessons and 869 exercises, including 48 vocabulary words, 22 grammar lessons, 10 kanji lessons and seven [scenario checkpoints](docs/BEGINNER.md). Five reading lessons practise comprehension of dialogues, notices, menus, timetables and messages. Vocabulary covers people, food and drink, places, and
everyday objects, time, transport, colours and everyday actions; kanji words display kana readings in both directions.
It covers all 46 basic kana, 25 voiced/semi-voiced kana, 33 common contracted
combinations plus three rare d-row forms, small っ, long vowels, particles and a
reading checkpoint. Every lesson has independent saved progress and replay.
Katakana covers all 46 basics, voiced forms, combinations, selected loanword sounds,
long-vowel mark ー, small ッ and similar-shape practice.
Filter the lesson list by group to navigate either script.
Open Word bank from the home toolbar to search all 48 vocabulary words offline
by kanji, kana or English. Filter by topic and open the matching lesson; returning
keeps your search. Browsing does not mark a lesson complete.
Practise flashcards from the filtered word bank: reveal answers, switch translation
direction, and repeat the deck. Flashcards are unscored self-study; they do not
change lesson completion or best scores.
Save words in the word bank to build a personal list. Saved words only combines
with search and topic filters, including for flashcards. Bookmarks stay on this
device after reopening; removing a bookmark leaves lesson progress unchanged.
After a saved lesson attempt, Review mistakes retries only missed questions.
Further reviews contain only the remaining mistakes. Review results never replace
lesson best scores. Regular lesson review queues last only for the current session.

Open Grammar practice from the shuffle icon in the home toolbar. Mixed sessions
sample 5, 10 or 20 questions across completed grammar lessons (10 by default).
The session uses fewer when the selected pool is smaller, without repeating questions. Choose topics to focus
both mixed sessions and saved-mistake review on selected completed lessons. Selection
stays while the practice page is open; reopening defaults to all completed topics.
Unselected topics keep their saved mistakes. Saved mistakes from
completed practice sessions persist offline and can be reviewed later; correcting
a question in a completed practice session removes it from this list. Practice
does not change lesson completion, best scores or vocabulary bookmarks. Leaving
early leaves the previous practice history unchanged. Regular lesson mistakes
are not automatically added to the practice list.

This milestone teaches recognition and reading through multiple-choice exercises.
Listening cards use device Japanese speech; handwriting/stroke-order assessment is not implemented. Daily review uses fixed spaced intervals.
Historical ゐ/ゑ and specialist loanword extensions are outside the modern core.
Grammar basics introduces は／です statements, じゃないです negatives, possession
with の, これ／それ／あれ and polite questions with か, then introduces six polite verb pairs,
ます／ません, direct objects with を, and action locations with で. Further lessons add destinations with に／へ,
clock times with に, and polite past actions with ました／ませんでした. Noun-past sentences and い／な-adjective descriptions follow. Existence and location lessons add あります／います and のうえ／のした／のなか. Past adjective descriptions and a mixed review follow, then preferences with がすきです and invitations with ませんか／ましょう. Further lessons distinguish wanting a thing (ほしいです) from wanting to act (〜たいです). Teaching notes precede
sentence selection, meaning checks and particle practice using familiar vocabulary.
See [grammar scope](docs/GRAMMAR.md).

See [hiragana curriculum](docs/CURRICULUM.md) and
[katakana curriculum](docs/KATAKANA.md), plus
[vocabulary scope](docs/VOCABULARY.md), for conventions and references.

## Daily review

Use the calendar icon on Home for up to 10 due questions from completed kana
and vocabulary lessons, plus kanji. Correct answers return after 1, 3, 7, 14 and then 30 days;
missed answers return tomorrow. Finish a session to save dates locally.
Leaving early keeps the previous schedule. See [daily review](docs/DAILY_REVIEW.md)
for scheduling rules and device checks.

## Run
Install Flutter **3.24.5**, JDK 17, Python 3 and the Android SDK.
This is a fixed initial toolchain, not a claim that it is the latest Flutter.
Run `flutter doctor` and complete Android SDK license setup.

```sh
python3 tool/bootstrap.py
flutter pub get
flutter run
```

The bootstrap generates the standard Android host from your installed Flutter SDK
(use the pinned version above to match CI) without replacing application source. Only Android is generated. The bootstrap applies the NihoPop launcher icon to the default host. See the [Android beta guide](docs/BETA.md) for signing, artifacts and device acceptance.
Generated host files are ignored until we need native customisations. Commit
those files and stop regenerating them when that milestone arrives.

Bootstrap also sets `kotlin.incremental=false` in `android/gradle.properties` for
both newly generated and existing hosts. This carries the local Kotlin build
workaround into repeatable project setup. It disables Kotlin incremental compilation,
which can make repeat Kotlin builds slower; it does not install dependencies or
resolve every Gradle/SDK error. Running bootstrap again updates this setting without
regenerating an existing host or duplicating the property. Other Gradle properties
and native files are preserved.

On Windows, run from the project root:
```powershell
python tool/bootstrap.py
flutter pub get
flutter build apk --debug
```
Then sync Gradle if Android Studio already has the project open.

The generated `android/` directory is ignored by Git. Switching branches in the same
checkout normally keeps it; a fresh clone/worktree needs bootstrap. Avoid deleting
it or running `git clean -fdx` if it contains local native customisations. After this
bootstrap change is merged into `develop`, create future feature branches from the
updated `develop` to inherit the fix. Branches created before that merge do not
contain it automatically. We continue using the current feature branch until then.

## Verify and build
```sh
python3 -m unittest discover -s tool -p 'test_*.py'
flutter analyze --fatal-infos
flutter test
flutter build apk --debug
```

GitHub Actions runs these checks and uploads `nihopop-debug-apk`. Download and
unzip it to install the APK on a test Android device. This is a debug build,
not a Play Store release. Release signing is not configured.
Dependencies are pinned directly; transitive dependencies are not yet locked.
Commit a generated pubspec.lock once the Flutter environment is available.

## Structure
- lib/lesson.dart: original content and lesson state, independent of widgets.
- lib/grammar.dart: twenty-two original beginner grammar lessons.
- lib/vocabulary.dart: eight original vocabulary lessons with kana readings.
- lib/vocabulary_words.dart: searchable reference, checked against lesson content.
- lib/word_bank.dart: offline word lookup and links to lessons.
- lib/saved_words.dart: device-local vocabulary bookmarks.
- lib/flashcards.dart: filtered, bidirectional flashcard practice.
- lib/progress.dart: device-local best score and completion.
- lib/main.dart: lesson list, teaching card, exercises and results.
- test/: scoring, persistence and full lesson widget regression tests.
- docs/QA.md: physical-device acceptance checks.

## Workflow
Branch from develop; PR into develop. Main is reserved for stable releases.
Do not merge automatically. Keep Android as the only supported platform.

## Scope and data
Progress stays on the device. Uninstalling or clearing data deletes it.
Leaving a lesson early discards that attempt. Completion records finishing all
questions, not mastery; best score is reported separately. Mistakes are explained
immediately. Handwriting and cloud sync
are not implemented yet. No Duolingo code, assets or curriculum are included.

During grammar practice, the **Grammar notes** book icon opens the current question’s
lesson notes. Return to the same question with your selection and feedback preserved.

## Listening practice

Open Word bank → Practise listening to hear filtered words at normal or slower speed,
then reveal their meanings. An installed offline Japanese TTS voice is required.
Run bootstrap and rebuild after pulling this branch. See [listening setup and QA](docs/LISTENING.md).

## Typed vocabulary practice

In Word bank, filter the words and tap the keyboard icon (Type readings). Type the taught kana reading for each English meaning. The checker ignores surrounding whitespace and accepts equivalent full-width hiragana or katakana; romaji, kanji and half-width kana are not accepted. The session score is temporary. On Android, verify Japanese keyboard composition, submission and returning to the same filters.

After finishing a typed session, choose **Retry missed words** to practise only the readings you missed, in their original order. Each retry shows its own score alongside the first attempt. Leaving the page discards the retry list.

## Build sentences

Open Grammar practice and tap the puzzle icon (Build sentences) for four starter prompts. Arrange shuffled kana tiles into a polite sentence; tap a placed tile to remove it. Check the model sentence and grammar note after each answer. This independent starter set is available before lesson completion and uses a temporary score.

## Study dashboard

Open the bar chart on Home to see completed lessons across the whole course. Continue learning opens the first unfinished lesson in course order. Daily review shows the existing queue size or the next scheduled date. The dashboard reads local progress and refreshes when you return from practice, resume the app or tap Refresh. Opening it does not record a lesson or a review.

The study dashboard shows completed and total lessons for each section, using the progress already saved on the device.

Open **Study dashboard → Progress backup → Copy backup** and save the text outside the app. To transfer or recover progress, paste the entire backup on the destination device, choose **Restore backup**, and compare the current and incoming counts before confirming replacement. An empty backup replaces existing progress with a fresh start.

**Kanji basics:** The first three lessons cover 一–十, month names from January to October, and number words for people and prices. Three more lessons teach the seven weekdays, calendar dates (年・月・日), and clock times (時・分・半). A schedule lesson introduces 午前 and 午後 and combines dates, weekdays and times on tickets and appointments. Three station lessons then teach entrance and exit signs, compass directions and left/right, and how to read meeting instructions that combine a time and an exit. Complete a lesson to unlock its questions in Daily review → Kanji. Scores and completion use the existing dashboard and progress backup.

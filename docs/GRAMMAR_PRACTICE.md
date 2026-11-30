# Grammar practice

Open the shuffle action in the home toolbar. Only completed grammar lessons are eligible.
A mixed session samples up to the chosen 5, 10 or 20 unique questions, selecting across shuffled topics
before taking another question from the same topic. Questions reuse original answers
and explanations. No new curriculum questions are counted.

Review saved mistakes samples up to the chosen session length of unresolved practice questions. A completed
session adds missed questions and removes correctly answered questions from its
attempted set. Untouched mistakes remain. Immediate mistake review uses the same
update path. Abandoned sessions do not update history.

Practice history is device-local, stored separately from lesson completion and best
scores under grammar-practice.mistakes.v1. Question references combine the versioned
lesson ID with its exercise index. Never reorder or replace exercises within an
existing versioned lesson: use a new lesson ID when changing question identity.
Unknown or ineligible references are ignored and removed on the next successful save.

Only completed practice sessions feed this list; regular lessons retain their
existing session-only mistake review. No mastery claims, spaced repetition schedule,
cloud sync or score-based unlocking are introduced. Save failures show a retry button.

Validation runs automatically in the existing Android workflow. Physical acceptance
steps are in docs/QA.md. Keep subsequent practice improvements on this feature branch
until its agreed milestone is verified on device.

## Topic selection
Choose topics opens a scrollable checklist of completed grammar lessons. Select all,
clear, or pick a subset, then Apply topics. Back cancels pending changes. No selected
topics disables both practice actions with guidance.

Selection filters both mixed practice and saved-mistake review. The page shows total
saved mistakes and the count in selected topics. Filtering does not delete mistakes,
and completing a filtered session preserves untouched mistakes from other topics.
Selections remain through sessions while this practice page is open; reopening it
resets to all completed topics. These preferences are not stored as progress.

## Grammar notes during practice
While answering a mixed or saved-review question, use the Grammar notes book icon
in the toolbar to read the originating lesson’s teaching notes. The read-only page
names that lesson. Back to question or Android Back returns to the same question,
retaining any selected answer or checked-answer feedback. Notes do not submit an
answer, complete a lesson or modify saved mistakes. The same source is available
during immediate mistake review. The icon is absent on introduction/result screens.

## Session length
Choose 5, 10 or 20 questions before starting either mode; the default is 10.
Preview counts show the actual size after topic filtering and the available pool.
A smaller pool produces a shorter session without duplicates. Changing the length
does not alter saved mistakes or lesson progress. The length remains while this
practice page is open, including after topic selection and returning from sessions;
reopening practice resets it to 10. This is not a saved progress preference.

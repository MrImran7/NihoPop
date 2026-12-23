# Android beta acceptance

CI builds the ordinary debug APK plus a release-mode APK, verifies its signature and uploads both. The release-mode artifact contains **nihopop-smoke.apk** when no tester key is configured. Its disposable certificate changes every run: use a fresh emulator or test profile. Do not uninstall your everyday copy to make a smoke build fit.

For upgrades, the repository owner configures NIHOPOP_BETA_KEYSTORE_B64 (a base64 PKCS12 tester key, alias beta) and NIHOPOP_BETA_PASSWORD as Actions secrets. Keep the same key for subsequent tester builds. The artifact then contains **nihopop-beta.apk**. Use the published certificate fingerprint to confirm that both versions share a signer. Use a dedicated beta key, never the Play upload key. Never commit keystores or passwords.

| Device check | Expected result |
|---|---|
| Install on a clean test device, enable airplane mode, open a lesson and complete it | Launcher displays the NihoPop speech-bubble icon. Lesson and score work offline. |
| Save a word, complete a lesson and copy a backup outside the app. Install a newer beta over it using adb install -r | App launches; score, bookmark and review queue survive. Both builds must share app ID and signer, and version code cannot decrease. |
| Restore on a clean test profile, compare counts, cancel, then confirm and test Undo | Cancel preserves state; Restore imports it; Undo recovers the previous state. |
| Test Japanese listening with and without a Japanese voice; enter a kana answer with a Japanese IME | Audio plays or provides a useful fallback; unfinished composing text is not graded. |
| At large system text size on a small display, use TalkBack to complete a lesson and return to the dashboard | Prompts and feedback are announced; all choices and navigation remain reachable by scrolling. |
| Launch a second time without network | Progress is retained and lessons remain available. |

Record app commit, device, Android version, install source and pass/fail for each row. Physical checks require a tester. This workflow does not publish to Google Play.

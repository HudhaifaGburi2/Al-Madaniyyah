# Store kids rules audit (tracker P2-14)

Audit of the app against Apple's and Google's kids rules, read live on 19 December 2026. It builds on `docs/store-rules-2026-12-19.md`, an earlier note from the same day. Not legal advice. Re-read the pages before submitting (P2-15).

Status words:

- **Meets:** seen in the code, with the file and line.
- **Gap:** something is missing in the app or the docs.
- **Needs Hg:** a store-console answer, a legal fact, an account or a decision.

"Today" means this build. "Later" means what the rule needs when a planned feature ships.

## Summary

Today the app meets the core kids rules on both stores. It has no ads, purchases, analytics or tracking packages. It makes no network requests, and the app's own main Android manifest declares no permission. Progress stays in one JSON file in the app's private folder. A parent gate (a 3-second hold, then a sum in words) stands in front of the parent area, the only grown-up area, and the app has no links out. There is no microphone code yet, and the speaking and donation switches are off by default. The app still has gaps: there is no privacy policy link or text in the app; the gate's spoken hint has no recording yet; and the app icons are Flutter's defaults. Two gaps this audit found were fixed the same day (f65abf9): the policy drafts no longer say the app uses the phone's text-to-speech, and the package guardrail now refuses crash reporters and checks every package in `pubspec.lock`. Nobody has checked the merged release manifest or the iOS privacy manifests yet. Many items wait on Hg: the published policy and its web address, the age bands, the age rating and IARC answers, the Data safety and App Privacy answers, and the legal questions on consent. The microphone, server, donation and account rules are listed as "Later". They apply when P1-02, P2-08, P2-09 and P2-10 ship.

## Pages read

All pages were read on 19 December 2026. Text in quote marks came back as quoted text; everything else is paraphrased.

| Page | URL | Shown date |
| --- | --- | --- |
| App Store Review Guidelines | https://developer.apple.com/app-store/review/guidelines/ | Last updated 16 October 2026 |
| Apple, Kids apps | https://developer.apple.com/app-store/kids-apps/ | none |
| Apple, Age ratings values and definitions | https://developer.apple.com/help/app-store-connect/reference/app-information/age-ratings-values-and-definitions | none; the last 18,040 characters were not read |
| Apple, App privacy details | https://developer.apple.com/app-store/app-privacy-details/ | none |
| Apple, Offering account deletion in your app | https://developer.apple.com/support/offering-account-deletion-in-your-app/ | none |
| Apple, NSMicrophoneUsageDescription | https://developer.apple.com/tutorials/data/documentation/bundleresources/information-property-list/nsmicrophoneusagedescription.json (the HTML page had no body text) | none |
| Apple, Privacy manifest files | https://developer.apple.com/tutorials/data/documentation/bundleresources/privacy-manifest-files.json (the HTML page had no body text) | none |
| Apple, Third-party SDK requirements | https://developer.apple.com/support/third-party-SDK-requirements/ | none |
| Google Play, Families policy | https://support.google.com/googleplay/android-developer/answer/9893335 | none |
| Google Play, Target audience and content | https://support.google.com/googleplay/android-developer/answer/9285070 | none |
| Google Play, Families self-certified ads SDKs | https://support.google.com/googleplay/android-developer/answer/9900633 | none |
| Google Play, User Data policy | https://support.google.com/googleplay/android-developer/answer/10144311 | none |
| Google Play, Data safety | https://support.google.com/googleplay/android-developer/answer/10787469 | none |
| Google Play, Account deletion | https://support.google.com/googleplay/android-developer/answer/13327111 | none |
| Google Play, Target API level | https://support.google.com/googleplay/android-developer/answer/11926878 | the current rule applies from 31 August 2026 |

These pages were not read:

- The Teacher Approved site.
- Any page named "Designed for Families". The Families and Target audience pages do not use that name.

What today's read adds to the earlier note:

- Google's age groups.
- The target API level rule.
- Apple's new age ratings and questions.
- Apple's privacy manifest list.
- Apple's Declared Age Range API.

The earlier note cites the User Data policy as answer/13316080; this audit read answer/10144311. Three of the earlier note's quotes came back in different words today, so treat them as paraphrase. `docs/privacy-policy-checklist.md` repeats them:

- "Don't collect persistent device identifiers (like AAID or IMEI) from children."
- "Don't collect data that is not critical to your app's core purpose."
- "Allow account deletion. This must be available both in-app and on an external web resource."

## Apple App Store

| Rule | What it asks | Status | Evidence or what is missing |
| --- | --- | --- | --- |
| 1.3 Kids Category | "These apps must not include links out of the app, purchasing opportunities, or other distractions to kids unless reserved for a designated area behind a parental gate." | Meets | No links out: nothing in `app/lib` uses url_launcher, `Uri` or an HTTP client. No purchases: `app/pubspec.yaml:30-44`. The only grown-up area opens through the gate: `app/lib/screens/map_screen.dart:125-130` leads to `app/lib/screens/parent_screen.dart:25-46`. Tested in `app/test/parent_area_test.dart:48`. The parent area holds the time limit, sound, speaking, donating and language settings (`parent_screen.dart:441-560`). The first-run language picker is not behind the gate (`app/lib/screens/first_run_screen.dart:50-60`). 1.3 does not ask for a gate there, but G-11 and the earlier note's "every setting" say more than the code does. |
| 1.3, 5.1.4 | "Apps in the Kids Category should not include third-party analytics or third-party advertising." | Meets | There are 8 direct dependencies (`app/pubspec.yaml:30-44`). None of the packages in `app/pubspec.lock` does ads, analytics, crash reporting or tracking. The check is `app/test/guardrails_test.dart:11-20`, but see the next row. |
| G-01 check (supports 1.3) | The test should fail on any SDK that collects data. | Meets (fixed in f65abf9) | `app/test/helpers/guardrails.dart` now also refuses crash reporters and other telemetry (crashlytics, sentry, bugsnag, datadog and others), and `forbiddenLockedPackages` checks every package in `pubspec.lock`; both checks are shown to fail on a bad example in `app/test/guardrails_test.dart`. |
| 1.3 | "Kids Category apps may not send personally identifiable information or device information to third parties." The Kids apps page adds: "even in sections intended for adults — unless the parent explicitly consents." | Meets today; Needs Hg later | Today the app sends nothing. The only `dart:io` use is the progress file (`app/lib/progress/progress_store.dart:7, 41-59`). The release manifest has no INTERNET permission: only `app/android/app/src/debug/AndroidManifest.xml:6` and `profile/AndroidManifest.xml:6` have it. Later, the planned server host, sync provider and AI summary provider (C-04) need a legal answer: do they count as third parties? |
| Kids apps page: parental gate | A gate is one of the "adult-level tasks that must be completed in order to continue". Apple's examples are a maths task and a question. | Meets (D-14) | A 3-second hold (`app/lib/design/components/parent_gate.dart:25`), then a sum of two numbers from 2 to 9 (`:50`), written in words (`:137`). A wrong answer goes back to the hold (`:58-69`). The gate stays open 5 minutes (`progress_store.dart:24`). Tested in `parent_area_test.dart:48, 58`. Risk: a 9- or 10-year-old who reads well can do this sum. Check this when the age band is chosen. |
| Kids apps page: spoken hint | "If your app is intended for pre-literate children, consider using a voiceover prompt to help kids know that they need to involve their parent." | Gap | The prompt is wired: `parent_screen.dart:62` plays `parentGateHint`. But `app/assets/audio/prompts/ar/` and `en/` are empty, so the gate is silent until IN-10 arrives. |
| 5.1.4 | Kids Category apps "must include a privacy policy". | Needs Hg | The drafts are `docs/privacy-policy.en.md` and `.ar.md`. Hg has not approved them, they are not published, and they still have `[[HG: ...]]` placeholders (P1-18). |
| 5.1.1(i) link | "All apps must include a link to their privacy policy in the App Store Connect metadata field and within the app in an easily accessible manner." | Gap | The parent area's Privacy section has one sentence and no link (`parent_screen.dart:556-557`, `app/lib/l10n/app_en.arb:317`). The link needs the policy web address from Hg. It must stay in the parent area, behind the gate, because it leaves the app (1.3). The App Store Connect field is Hg's (P2-13). |
| 5.1.1(i) content | The policy must "Identify what data, if any, the app/service collects" and "Explain its data retention/deletion policies". | Gap; Needs Hg | Fixed in f65abf9: the drafts said instructions use the phone's text-to-speech; they now say spoken instructions are recordings inside the app, as `app/lib/audio/device_audio.dart` plays (C-13, C-26). The retention periods are placeholders for Hg. |
| 5.1.1(ii) consent | "Apps must also provide the customer with an easily accessible and understandable way to withdraw consent." | Meets | A consent sheet with Agree and Not now (`parent_screen.dart:447-477`). A withdraw button turns off speaking and donating (`:527-530`). All three are off by default (`progress_store.dart:68-70`). The microphone check is `canUseMicrophone` (`progress_store.dart:28`). Tested in `parent_area_test.dart:157, 194`. |
| 5.1.1(ii), App Privacy answers | Purpose strings and privacy answers describe what the app really does. | Gap (decision) | The speaking switch and the consent text say a clip "goes to our server" (`app_en.arb:308`), but this build has no server and no INTERNET permission. The speaking switch says it is not ready (`app_en.arb:305`). The donate switch does not say so, and it can be turned on after consent (`parent_screen.dart:535-541`, `app_en.arb:314`). Hg decides: hide both switches until P1-02, or mark both as not ready. |
| Microphone (5.1.1(ii), 2.5.14, Info.plist) | Apple's key page: "This key is required if your app uses APIs that access the device's microphone." 2.5.14: "Apps must request explicit user consent and provide a clear visual and/or audible indication when recording". | Meets today; Later for P1-02 | No microphone code exists, so `app/ios/Runner/Info.plist` rightly has no `NSMicrophoneUsageDescription`. The audio_session README says its microphone code is left out by default in 0.2.x. When P1-02 ships, it needs: a microphone purpose string in each language, the `AUDIO_SESSION_MICROPHONE=1` build option if audio_session records, and a visible listening state on the mic button (`app/lib/design/components/md_components.dart:230`). |
| 5.1.1(iii), (iv) | "Apps should only request access to data relevant to the core functionality of the app". Offer "alternative solutions for users who don't grant consent." | Meets | Only nicknames (12 characters at most), a picture chosen from 8, and progress are stored (`progress_store.dart:1-5, 17-21`). The file is in the app support folder (`app/lib/main.dart:24`, `progress_store.dart:475-478`). With speaking off, children listen and tap (`app_en.arb:304`). |
| 5.1.1(v), account deletion | "If your app supports account creation, you must also offer account deletion within the app." The help page says: "Offer to delete the entire account record, along with associated personal data." | Meets today; Later for P2-09 | There is no sign-in and no account code, and the app works without a login. Later: delete the whole record from the parent area. If Sign in with Apple is used, revoke its tokens with Apple's REST API. |
| 5.1.4 birthdate and contact | "Apps may ask for birthdate and parental contact information only for the purpose of complying with these statutes". | Meets today; Needs Hg later | The app asks for neither. Later, the sign-in email for accounts needs a legal check (see `docs/privacy-policy-checklist.md`). |
| 5.1.4 gate vs consent | "the parental gate requirement for the Kid's Category is generally not the same as securing parental consent to collect personal data under these privacy statutes." | Needs Hg (legal) | Before the speaking check or donations ship, a lawyer must say whether agreeing in the parent area is enough consent under COPPA and GDPR. |
| 2.3.6 age rating | "Answer the age rating questions in App Store Connect honestly". The ratings are 4+, 9+, 13+, 16+ and 18+. The questions now cover In-App Controls (Parental Controls, Age Assurance) and Capabilities (Unrestricted Web Access, User-Generated Content, Messaging and Chat, Advertising). | Needs Hg | Expected answers: no web access, user content, chat or ads; no age assurance. The daily time limit (`parent_screen.dart:489-499`) may count as Parental Controls. Hg answers this in P2-13. |
| Kids Category age band | "Choose whether your app or game is appropriate for ages 5 and under, 6-8, or 9-11." | Needs Hg | Pick one band (P2-13). The earlier note suggests 6-8. |
| 2.3.8 metadata | "Use of terms like "For Kids" and "For Children" in app metadata is reserved in the App Store for the Kids Category." Icons must "adhere to a 4+ age rating". | Meets (name); Gap (icons) | The name is "Al-Madaniyyah" (`Info.plist:10`, `app/android/app/src/main/res/values/strings.xml`, `app_en.arb:3`) and "المدنية" (`values-ar/strings.xml`). The launcher icons are byte-for-byte Flutter's template icons (`app/android/app/src/main/res/mipmap-*`, `app/ios/Runner/Assets.xcassets/AppIcon.appiconset`). They wait for the logo (IN-07). |
| 3.1.1 purchases | "If you want to unlock features or functionality within your app ... you must use in-app purchase." | Meets | The app has nothing to buy and no billing package (G-01). |
| 4.5.4 push | "Push Notifications must not be required for the app to function". | Meets | No notification code and no entitlements file in `app/ios`. |
| Privacy manifests | The SDK list names "Flutter" and "path_provider". "You must include the privacy manifest for any SDK listed below when you submit new apps". | Needs check | `app/ios/Runner` has no `PrivacyInfo.xcprivacy`. path_provider_foundation 2.6.1 has no native iOS code, and just_audio's iOS code has no manifest. Whether Flutter's framework brings its own manifest, and whether the app needs one, can only be checked in a Mac build (P1-16, IN-06). |
| App Privacy answers | Data "processed only on device is not "collected" and does not need to be disclosed". Data "sent to your servers then immediately discarded after servicing the request" need not be disclosed. "Audio Data: The user's voice or sound recordings". | Needs Hg | Version 1 collects nothing. Later, donated clips are Audio Data. The speaking clip, deleted at once, likely needs no disclosure. Hg answers this in P2-13. |
| Declared Age Range | "You can use the Declared Age Range API to provide age-appropriate content and experiences based on a child's age range." | Not needed | The API is optional, and the app shows the same content to every age. |

## Google Play

| Rule | What it asks | Status | Evidence or what is missing |
| --- | --- | --- | --- |
| Families: content | "Your app's content that is accessible to children must be appropriate for children." | Meets (design) | Lessons come only from the book (G-02), and a teacher approves them before release (G-17, IN-04, P2-02). There are no ads, links, chat or user content. |
| Target audience | The age groups are "Ages 5 and under," "Ages 6-8," "Ages 9-12," and up. A listing that appeals to children must match the target audience. | Needs Hg | For ages 5 to 10, likely "5 and under", "6-8" and "9-12": children only, so all Families rules apply. Hg sets this in P2-13. |
| Families: Play Console answers | Answer the Target audience, Data safety and IARC questions accurately, and keep them up to date (paraphrase). | Needs Hg | P2-13. |
| Data safety form | "Even developers with apps that do not collect any user data must complete this form" "and provide a link to their privacy policy." The account deletion page adds: "All developers must complete new Data deletion questions in the Data safety form". | Needs Hg | Version 1: data "only processed locally on the user's device" "does not need to be disclosed". Later: "User data transmitted off device that is processed ephemerally needs to be included in your form response". Donated clips are "Voice or sound recordings". |
| Families: children's data | "You must disclose the collection of any personal and sensitive information from children in your app." The list includes "microphone and camera sensor data". | Meets today | Nothing leaves the phone. The policy draft already describes the clip and donations (P1-18). |
| Families: AD_ID | "Apps solely targeted to children should not request AD_ID permission when targeting Android API 33 or higher." | Meets (source); Needs check (merged) | `app/android/app/src/main/AndroidManifest.xml` declares no permission, and the app has no ads SDK. Nobody has checked a merged release manifest: there is no build in `app/build`. just_audio brings media3-exoplayer 1.4.1 (`just_audio/android/build.gradle:71-72`), which may add a network-state permission. |
| Families: location | "Apps that solely target children may not request location permission, or collect, use, and transmit precise location." | Meets | No location permission or package. |
| Families: identifiers | "Apps that solely target children must not transmit Android advertising identifier (AAID), SIM Serial, Build Serial," and other device IDs, IMEI included. | Meets | The app reads no device ID. Profile IDs are `p1` to `p4` (`progress_store.dart:348`), and nothing is sent. |
| Families: SDKs | "Apps that solely target children must not contain any APIs or SDKs that are not approved for use in primarily child-directed services." | Meets | The direct packages are Flutter UI, intl, path_provider and just_audio, which plays local files (`app/pubspec.yaml:30-44`). See the G-01 gap in the Apple table. |
| Families: ads SDKs | Self-certified ads SDKs are "only required if you are using ads SDKs to serve ads to children". | Meets | No ads. |
| Families: law | "Adhere to laws like COPPA and GDPR regarding children's data." | Needs Hg (legal) | See "For legal review" in `docs/privacy-policy-checklist.md`. |
| User Data: policy link | "All apps must post a privacy policy link in the designated field within Play Console" and "a privacy policy link or text within the app itself." Apps with no personal data "must still submit a privacy policy." | Gap; Needs Hg | Same gap as Apple 5.1.1(i): `parent_screen.dart:556-557` has no link and no policy text. Google also accepts the text itself in the app; Apple asks for a link. |
| User Data: policy page | The policy must be at "an active, publicly accessible and non-geofenced URL (no PDFs)". It must include "Developer information and a privacy point of contact" and "The developer's data retention and deletion policy." | Needs Hg | The web address, the contact details and the retention periods are placeholders (P1-18). |
| User Data: disclosure | The disclosure "Cannot only be placed in a privacy policy" and "Must require affirmative user action". "Requests for in-app user consent and runtime permission requests must be immediately preceded by an in-app disclosure". | Meets today; Later for P1-02 | The consent sheet is in the app and has an Agree button (`parent_screen.dart:452-476`). No runtime request exists yet. Later: ask Android for RECORD_AUDIO right after Agree, in the parent area, not later in a child's lesson. Add RECORD_AUDIO and INTERNET to the main manifest then. |
| User Data: security | Transmit data "using modern cryptography" (the example given is HTTPS). | Meets today | Nothing is sent. G-10 plans HTTPS for the clip. |
| User Data: account deletion | Users need "a readily discoverable option to initiate app account deletion from within your app and outside of your app". "Temporary account deactivation, disabling, or "freezing" the app account does not qualify as account deletion." | Meets today; Later for P2-09 | No accounts. Later: deletion in the app, plus a web address in Play Console (Hg). |
| Target API level | "New apps and app updates must target Android 16 (API level 36) or higher to be submitted to Google Play" (from 31 August 2026). | Meets | `app/android/app/build.gradle.kts:23` uses `flutter.targetSdkVersion`, which is 36 in the Flutter 3.50.3 SDK in use (`packages/flutter_tools/gradle/src/main/kotlin/FlutterExtension.kt:34` in the SDK). Check this again in the first release build. |
| Teacher Approved, Families badge | Compliant apps "can opt in to be rated for the Teacher Approved program". Apps can also display a badge saying they are "Committed to follow the Play Families Policy". | Needs Hg | Both are optional opt-ins (P2-13). |

## Seen in passing (not kids rules, but they block a store upload)

- Release builds are signed with the debug key (`app/android/app/build.gradle.kts:34-37`).
- The application ID still has the template's TODO (`:18-19`).
- Both belong to P1-16 and IN-06.

## Open items

Items 2, 3 and 4 are done; 17 remain open.

Owner Claude means a change in the repo. Owner Hg means a store console, a legal fact, an account or a decision.

1. **Add a privacy policy entry to the parent area.** Owner: Claude (P2-12, P1-18). It goes in the Privacy section of `app/lib/screens/parent_screen.dart` (under `_Heading(t.privacyTitle)`), behind the gate. Either open the published page (this adds a URL launcher package and needs the address from item 8) or show the bundled policy text with its web address. Showing the text alone meets Google; Apple asks for a link.
2. **Done (f65abf9).** **Fix the text-to-speech sentence in the policy drafts.** Owner: Claude (P1-18). It is in `docs/privacy-policy.en.md:34` and `docs/privacy-policy.ar.md:36`. Say that spoken instructions are recordings bundled with the app, which matches `app/lib/audio/device_audio.dart:1-3`.
3. **Done (f65abf9).** **Widen the package guardrail.** Owner: Claude (G-01). Make `app/test/helpers/guardrails.dart:19-23` also catch crash reporters and similar SDKs (for example crashlytics, sentry, bugsnag, instabug, datadog, firebase_analytics). Also check `pubspec.lock`, so transitive packages are covered.
4. **Done (Q-13 as recommended, C-43).** **Settle the speaking and donate switches.** Owner: Hg decides, then Claude changes the Speaking checks and Donate recordings switches in `parent_screen.dart` and `app/lib/l10n/*.arb` (P1-12). Either hide both until P1-02 ships, or mark both as not ready. Now both are marked not ready: Speaking checks says it will start in an update, and Donate recordings is shown off and cannot be turned on, with a note that this version records and keeps nothing. The microphone consent no longer offers donating.
5. **Check the merged release Android manifest.** Owner: Claude (P1-16). Build a release AAB locally. This can be done now, because release builds still sign with the debug key; this audit only skipped it because a build writes files. Confirm that the merged manifest asks for no INTERNET, AD_ID, location or other unexpected permission. Note any network-state permission that media3 adds, and add this check to CI.
6. **Check the iOS privacy manifests.** Owner: Claude (P1-16, IN-06). In the first Mac build, confirm that Flutter's framework includes its privacy manifest. Then decide whether `app/ios/Runner` needs its own `PrivacyInfo.xcprivacy`.
7. **Supply the logo.** Owner: Hg (IN-07); then Claude replaces the template launcher icons for Android and iOS.
8. **Approve and publish the privacy policy.** Owner: Hg (P1-18). Fill in the placeholders: legal name, contact, retention, server region. Publish it as an HTML page at a public address (not a PDF), and enter that address in App Store Connect and Play Console (P2-13).
9. **Record the gate's spoken hint.** Owner: Hg (IN-10, P1-08). Until then `parentGateHint` is silent.
10. **Choose the age bands.** Owner: Hg (P2-13). Apple's Kids band is one of 5 and under, 6-8 or 9-11. Google's target audience is likely "5 and under", "6-8" and "9-12". Then confirm that D-14 (two numbers from 2 to 9) is still hard enough for the oldest children in the chosen band, or harden the gate (C-17, Q-08).
11. **Answer Apple's age rating questions and Google's IARC questionnaire.** Owner: Hg (P2-13). This includes whether the daily limit counts as Parental Controls.
12. **Fill in Google's Data safety form and Apple's App Privacy answers.** Owner: Hg (P2-13). For version 1, no data is collected. Answer Google's data deletion questions too. Update both answers when the speaking check, donations or accounts ship.
13. **Get legal answers before any data leaves the phone.** Owner: Hg (P1-18, C-04). Questions:
    - Is agreeing in the parent area enough consent under COPPA and GDPR?
    - Do the server host, the sync provider and the AI summary provider count as "third parties" under Apple 1.3?
    - Does a sign-in email fit Apple 5.1.4?
14. **Answer Q-10, the backup scope.** Owner: Hg (P1-18). `android:allowBackup` is not set in `app/android/app/src/main/AndroidManifest.xml`, so Android's default backup applies, and iOS backs up the support folder. The policy text depends on the answer.
15. **Reword P2-13 in `tracker.yml`.** Owner: Claude, once Hg agrees. Google's pages now say "Families policy" and "Target audience and content", not "Designed for Families".
16. **Meet the microphone rules when P1-02 ships.** Owner: Claude (P1-02, G-10, G-11). The list:
    - Add `NSMicrophoneUsageDescription` in each language.
    - Add RECORD_AUDIO and INTERNET to `app/android/app/src/main/AndroidManifest.xml`.
    - Set `AUDIO_SESSION_MICROPHONE=1` if audio_session records.
    - Ask the operating system for the microphone right after the parent's Agree.
    - Show a visible listening state.
    - Send clips over HTTPS only.
17. **Build donation deletion together with donations.** Owner: Claude (P2-10).
18. **Meet the account rules when accounts ship.** Owner: Claude (P2-08, P2-09):
    - Delete the whole account from the parent area.
    - Revoke Sign in with Apple tokens.
    - Hg supplies the web deletion address for Play Console.
19. **Make the decisions needed in the store consoles.** Owner: Hg (P2-13, IN-06):
    - Enter the app in Apple's Kids Category.
    - Opt in or out of Teacher Approved and the Families badge.
    - Write the listings in each language, without "For Kids" unless the app is in the Kids Category.
20. **Re-read every page above before submitting.** Owner: Claude (P2-15). Also read the Teacher Approved site and the unread end of Apple's age-ratings page.

# Apple and Google kids rules, as read on 19 December 2026

The source record for the store audit (tracker P2-14) and the privacy policy (P1-18). Every quote was read from the official page named beside it on 19 December 2026. Re-read the pages before submitting (P2-15): the rules change.

## Pages read

| Page | Shown date |
| --- | --- |
| App Store Review Guidelines, https://developer.apple.com/app-store/review/guidelines/ (1.3, 2.3.6, 2.3.8, 2.5.14, 2.5.18, 4.5.4, 5.1.1, 5.1.2, 5.1.4) | Last updated 16 October 2026 |
| Apple, Kids apps, https://developer.apple.com/app-store/kids-apps/ | none shown |
| Apple, 5.1.1(v) account deletion, https://developer.apple.com/help/app-review/guideline-reference/5-1-1-account-deletion | none shown |
| Google Play Families policy, https://support.google.com/googleplay/android-developer/answer/9893335 | none shown |
| Google Play Families self-certified ads SDKs, answer/9900633 | none shown |
| Google Play User Data policy, answer/13316080 | none shown |
| Google Play account deletion, answer/13327111 | none shown |
| Google Play Data safety, answer/10787469 | none shown |

Not read yet: Google's Target audience and content page (answer/9285070), which sets the age groups; the Teacher Approved site; Apple's iCloud backup documentation. Read them before P2-13.

## Apple

- **1.3 Kids Category.**
  - "These apps must not include links out of the app, purchasing opportunities, or other distractions to kids unless reserved for a designated area behind a parental gate."
  - "Kids Category apps may not send personally identifiable information or device information to third parties."
  - "Apps in the Kids Category should not include third-party analytics or third-party advertising."
  - Once in the Kids Category, an app "will need to continue to meet these guidelines in subsequent updates, even if you decide to deselect the category."
- **5.1.4 Kids.**
  - "Apps intended primarily for kids should not include third-party analytics or third-party advertising."
  - Birthdate and parental contact may be asked "only for the purpose of complying with these statutes".
  - Kids apps must include a privacy policy.
  - "the parental gate requirement for the Kid's Category is generally not the same as securing parental consent to collect personal data under these privacy statutes."
- **Parental gates (Kids apps page).**
  - A gate is an "adult-level task" that must be done to continue. Apple's examples are a maths task and a question.
  - "If your app is intended for pre-literate children, consider using a voiceover prompt to help kids know that they need to involve their parent."
- **5.1.1 Data collection and storage.**
  - (i) "All apps must include a link to their privacy policy in the App Store Connect metadata field and within the app in an easily accessible manner."
  - (i) The policy explains "how a user can revoke consent and/or request deletion of the user's data."
  - (ii) An "easily accessible and understandable way to withdraw consent."
  - (iii) "Apps should only request access to data relevant to the core functionality of the app".
  - (iv) Offer alternatives when a person does not grant a permission.
  - (v) "If your app supports account creation, you must also offer account deletion within the app."
- **5.1.1(v) help page.**
  - "Offer to delete the entire account record, along with associated personal data."
  - "only offering to temporarily deactivate or disable an account is insufficient."
  - Do not require a phone call or an email to delete.
- **5.1.2 Data use.**
  - (i) Disclose sharing with third parties and "obtain explicit permission before doing so."
  - (ii) "Data collected for one purpose may not be repurposed without further consent".
- **2.5.14 Recording.** "Apps must request explicit user consent and provide a clear visual and/or audible indication when recording".
- **Metadata.**
  - 2.3.6: answer the age rating questions honestly.
  - 2.3.8: icons and screenshots fit a 4+ rating. "For Kids" and "For Children" are reserved for the Kids Category.
  - Kids age bands: "5 and under, 6-8, or 9-11."
- **4.5.4 Push.** No promotional push without an explicit opt-in.

## Google Play

- **Families policy.**
  - Content children can reach "must be appropriate for children."
  - Answer the Target audience, Data safety and IARC questions accurately.
  - "You must disclose the collection of any personal and sensitive information from children". Sensitive data includes "microphone and camera sensor data".
  - "Apps solely targeted to children should not request AD_ID permission".
  - "Apps that solely target children may not request location permission".
  - "must not transmit Android advertising identifier (AAID)".
  - "must not contain any APIs or SDKs that are not approved for use in primarily child-directed services".
  - Comply with COPPA and GDPR.
  - "Don't collect persistent device identifiers (like AAID or IMEI) from children."
  - Google sets no parental gate rule. Teacher Approved is an opt-in.
- **Ads.** Only Families self-certified ads SDKs, and only if ads are shown. No ads at launch for child-only apps.
- **User Data policy.**
  - "Allow account deletion. This must be available both in-app and on an external web resource."
  - Deactivating or freezing an account "does not qualify as account deletion."
  - "Don't collect data that is not critical to your app's core purpose."
  - Send data over HTTPS.
  - Put the privacy policy link in the app. "Apps that do not access any personal and sensitive user data must still submit a privacy policy."
  - The policy page must be a "publicly accessible and non-geofenced URL (no PDFs)".
  - A prominent disclosure "Cannot only be placed in a privacy policy". Consent needs "affirmative user action".
- **Data safety.**
  - Nicknames count as "Name".
  - Kept voice clips would count as "Voice or sound recordings" (none are kept: D-16).
  - Data used only in memory is ephemeral, but it is still declared.
  - Data processed only on the phone needs no declaration.
  - Crash logs are declared if a crash reporter is used.

## What this means for the app

1. **No third-party SDKs that collect anything:** no analytics, ads or crash reporter. Every package added to the app is checked against this rule; the pubspec guardrail test enforces it (G-01).
2. **Parent gate:** it stands before the parent area, every link out, sign-in and every setting (G-11). It has a spoken prompt for children who cannot read yet.
3. **Microphone:**
   - The parent agrees before first use.
   - A visible and audible cue shows while recording.
   - Listen-and-tap works with the microphone off.
   - No recording is kept, and there is no donating (D-16).
4. **Accounts (if any):** optional. They can be deleted in the app, removing the whole record, and also from a web page (Google).
5. **Permissions:** no location, contacts, photos, AD_ID or device identifiers. Check the merged Android manifest of every build, because plugins can add permissions.
6. **Privacy policy:** linked in both store listings and inside the app (behind the gate), at a public web address that is not a PDF.
7. **Age band:** Apple 6-8 fits ages 5 to 10 best. Google's age groups are still to be read.
8. **No promotional notifications.**

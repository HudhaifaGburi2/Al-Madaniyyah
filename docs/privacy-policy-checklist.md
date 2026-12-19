# Privacy policy checklist

> DRAFT, for `privacy-policy.en.md` and `privacy-policy.ar.md`. Not legal advice. Requirements are quoted from `docs/store-rules-2026-12-19.md` (read 19 December 2026; the file is in the app-foundation worktree and not yet on this branch); re-read the live pages before submitting (P2-15). Tracker task P1-18 is done only when Hg approves the policy text.

Status:

- **Met:** the policy text covers it, in the section named.
- **App side:** the rule is about the app or the store listing, not the policy text. The policy only describes it; the task named builds it.
- **Open:** needs a fact from Hg or a legal answer.

## Apple

| Rule | Requirement | Status | Where, or what is open |
| --- | --- | --- | --- |
| 5.1.4 | Kids apps must include a privacy policy. | Open | These two files, once Hg approves them and they are published. |
| 5.1.1(i) | A link "in the App Store Connect metadata field and within the app in an easily accessible manner." | App side, Open | Needs `[[HG: policy web address]]`. The in-app link sits behind the parent gate (G-11). |
| 5.1.1(i) | Explain "how a user can revoke consent and/or request deletion of the user's data." | Met | The speaking check; Donating recordings; Accounts (later); Children's rights and deleting data. |
| 5.1.1(ii) | An "easily accessible and understandable way to withdraw consent." | App side | The policy names the switches; the parent area must have them (P1-11, P1-12). |
| 5.1.1(iii) | Only data "relevant to the core functionality of the app". | Met, App side | What we collect. Every stored field is reviewed at each gate (G-12). |
| 5.1.1(iv) | Alternatives when a permission is not granted. | Met | The speaking check: listen-and-tap. |
| 5.1.1(v) and help page | Account deletion in the app; the whole record; deactivating is "insufficient"; no phone call or email. | Met | Accounts (later). Built in P2-09. |
| 5.1.2(i) | Disclose sharing with third parties and "obtain explicit permission before doing so." | Open | The server host, the account provider and the AI summary provider are placeholders, because C-04 is not confirmed. Explicit permission is the parent turning the switch on. |
| 5.1.2(ii) | "Data collected for one purpose may not be repurposed without further consent". | Met | Donating recordings ("nothing else"); Changes to this policy. |
| 1.3, 5.1.4 | No third-party analytics or advertising; no personal or device information "to third parties". | Met, Open | What we collect. Open: whether the server host and the AI summary provider, working for us, count as third parties under 1.3. Confirm their terms (nothing kept, no training on our data) before accounts ship. |
| 1.3 | Links out and purchases only behind a parental gate. | Met, App side | The parent gate (G-11, P1-10). |
| 5.1.4 | Birthdate and parental contact may be asked "only for the purpose of complying with these statutes". | Open (legal) | The policy makes no birthdate claim. The account's sign-in email is parental contact used for sync, not only for compliance; check whether that fits 5.1.4 before accounts ship. |
| 5.1.4 | "the parental gate ... is generally not the same as securing parental consent" under privacy statutes. | Open (legal) | The policy calls the gate a grown-up check, not proof of identity. Whether the parent-area agreement is enough consent for the speaking check and donations is for a lawyer. |
| 2.5.14 | "explicit user consent" and "a clear visual and/or audible indication when recording". | Met, App side | The speaking check. Built in P1-02 and P1-12. |

## Google Play

| Policy | Requirement | Status | Where, or what is open |
| --- | --- | --- | --- |
| User Data | A policy link in the app, even for apps with no personal data. | App side | Behind the parent gate; all languages in P2-12. |
| User Data | A "publicly accessible and non-geofenced URL (no PDFs)". | Open | `[[HG: policy web address]]`, published as an HTML page; the same address in Play Console. |
| User Data | Account deletion "both in-app and on an external web resource"; freezing "does not qualify". | Met, Open | Accounts (later). Needs `[[HG: account deletion web address]]`. |
| User Data | "Don't collect data that is not critical to your app's core purpose." | Met | What we collect. |
| User Data | Send data over HTTPS. | Met | The speaking check. |
| User Data | A prominent disclosure "Cannot only be placed in a privacy policy"; consent by "affirmative user action". | App side | The microphone consent screen and the donation switch need their own disclosure text (P1-12). |
| Families | "disclose the collection of any personal and sensitive information from children", including "microphone and camera sensor data". | Met | The speaking check; Donating recordings. |
| Families | No AD_ID, no location permission, no AAID, no persistent device identifiers. | Met, App side | What we collect. Check the merged manifest of every build. |
| Families | No APIs or SDKs "not approved for use in primarily child-directed services". | Met, App side | What we collect; the G-01 test. |
| Families | Comply with COPPA and GDPR. | Open (legal) | See "For legal review" below. |
| Data safety | The form matches the policy: the speaking clip is a voice recording, ephemeral but still declared; donated clips are voice recordings; account email or user ID; synced progress; nicknames count as "Name" if they ever leave the phone. On-phone data is not declared. | App side | P2-13. |

## For legal review

The store page says only "Comply with COPPA and GDPR." The points below are general knowledge of what a lawyer is likely to check, not requirements verified for this draft.

- **COPPA notice:**
  - the operator's name, address, phone and email (Contact; all placeholders);
  - what is collected and how it is used;
  - the parent's right to review, delete and refuse further collection (Children's rights and deleting data);
  - how long data is kept (donated recordings and accounts: placeholders).
- **Consent for a child's voice clip:** does it need verifiable parental consent under COPPA, and by what method? The parent gate is not one (Apple 5.1.4).
- **GDPR for children:**
  - who is responsible for the data;
  - the legal basis for the speaking check and for donations;
  - the server region, and any transfer out of the user's country;
  - how long data is kept;
  - the right to complain (in Children's rights and deleting data);
  - the age of digital consent, which differs by country.
- **Local law:** whether the laws of `[[HG: country and governing law]]` add anything.

## Facts only Hg can give

Each is a `[[HG: ...]]` placeholder, identical in both languages.

| Placeholder | Used in |
| --- | --- |
| publisher legal name | Intro, Contact |
| contact email | Contact |
| postal address | Contact |
| phone number | Contact (COPPA lists a phone number) |
| country and governing law | Children's rights and deleting data |
| effective date | Top |
| policy web address | Top; both store listings |
| server region | The speaking check; Donating recordings; Accounts (later) |
| server hosting provider | The speaking check (C-04 proposes Cloud Run; not confirmed) |
| IP address retention | The speaking check: does the server or its host keep request logs with IP addresses, and for how long? |
| donated recordings retention period | Donating recordings |
| account and sync provider | Accounts (later) (C-04 proposes Supabase; not confirmed) |
| AI summary provider | Accounts (later) (C-04 proposes a small Claude model; not confirmed) |
| account deletion web address | Accounts (later); Google User Data |
| backup deletion period | Accounts (later): how long deleted account data stays in server backups |

## Open questions about the app

Settle these before the text is final.

1. **Backup scope.** Asked as Q-10 in tracker.yml. D-15 says the phone's backup may copy the child's stars, but the saved file now also holds nicknames, avatars, which items were missed, practice days and settings, and Android's and iOS's default backups copy the whole file. The policy text already describes the whole file. Recommended answer: widen D-15 to the whole file. It stays in the parent's own iCloud or Google account, and excluding it would lose a child's progress when the phone is replaced.
2. **Deleting on-phone data in the app.** Settled: the parent area can delete a child (with a question first) and start a child's progress again (P1-11). Both policy texts now say so.
3. **Donated clips carry no names, yet can be deleted.** The parent area needs a way to find one phone's donations, such as a random donor ID kept on the phone. Can donations still be deleted after the app is removed? Settle this in P2-10 and adjust the text.
4. **Do nicknames and avatars sync with accounts?** If they do, add them to Accounts (later) and declare "Name" in Data safety.
5. **Where the weekly summary arrives.** In the app, or by email? If by email, say so.
6. **GATE-0.** The speaking check ships only if the ear passes (G-09, C-12). If it fails, "record and compare with the reciter" may use the microphone on the phone only, and the speaking-check section needs rewriting.
7. **Content packs (P2-11).** Downloading lesson packs will contact a server. Add a line when packs ship.
8. **Notifications.** None are planned. If streak reminders are added, update the policy; 4.5.4 then applies.
9. **Text-to-speech.** The policy says only that the app gives the phone's speech engine its interface words. It does not claim the engine works offline; some engines use the internet.
10. **Translations.** The other 18 languages come with P2-12. The Arabic text has not yet had a native speaker's read (IN-08, P1-13).
11. **Who can listen to donated recordings?** They are the only child audio that is kept. Our team only, or also the teacher who scores recordings (P0-19, P3-02)? Say so in Donating recordings.
12. **Statements Claude added that no decision or task in the tracker states.** Confirm or change each:
    - the clip is sent "and which item it is" (the server needs the target item to judge);
    - an account keeps "an email address, or the account ID Apple or Google gives us";
    - Changes to this policy promises to ask for agreement in the parent area before data is used in a new way (meets 5.1.2(ii); a commitment for Hg to accept);
    - the parent gate is described as "a small task for grown-ups", without the hold-and-sum details, because a cool-down may be added after the beta (D-14, Q-08).

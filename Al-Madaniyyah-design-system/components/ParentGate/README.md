# ParentGate

The gate between the child's world and every grown-up screen: settings, the progress report, language, privacy and anything that leaves the app.

- **Consumer provides:** `onPassed`, `hint` text from ARB (`parentGateHint`), which is also spoken.
- **Version 1 gate:** press and hold a key icon for 3 seconds while a `brand` ring fills, then answer one simple sum shown in words ("seven plus five") with a number pad. Words, not digits, so a pre-reader can't solve it by matching.
- **Why:** Apple's Kids Category and Google's Families policy require a parental gate before links out, settings that change data, and contact forms. The app is fully free, so there is no purchase to gate.
- **Look:** a raised card on `scrim`. After passing, the parent area uses the dark-capable theme and `body` (17px) text with 48px targets.
- **Behaviour:** the gate stays open for 5 minutes, then closes when the child screen returns.

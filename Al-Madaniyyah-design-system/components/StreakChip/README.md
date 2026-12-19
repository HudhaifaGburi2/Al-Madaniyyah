# StreakChip

A pill at the top of the map showing how many days in a row the child has practised, with the weekly streak shield beside it.

- **Consumer provides:** `days`, `shieldAvailable` (bool), `practisedToday` (bool).
- **Look:** `gold-soft` pill, flame in `gold`, number in `number`-weight `gold-ink`, locale digits. Before today's practice the chip is `surface-sunken` and `ink-muted`; it warms to gold after the first level.
- **Shield:** one per week, used automatically on a missed day, shown in `sky`. Tell the child kindly: "Your shield kept your streak safe!" Never shame a lost streak; it just starts again at 1.
- **Tap:** opens a calendar strip of the last 7 days. Days are a fixed week order for the locale (week starts Saturday for most Arabic locales, Monday elsewhere; take it from `MaterialLocalizations.firstDayOfWeekIndex`).

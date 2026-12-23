// The words and pictures of the fruits and habits, shared by the child's and the
// parents' screens.
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../audio/lesson_audio.dart';
import '../design/icons.dart';
import '../design/locales.dart';
import '../design/md_theme.dart';
import '../l10n/app_localizations.dart';
import '../progress/days.dart';
import '../progress/gifts.dart';

String fruitWord(L10n t, Fruit f) => t.fruitName(f.name);

String habitWord(L10n t, Habit h) => switch (h) {
  Habit.washHands => t.habitWashHands,
  Habit.water => t.habitWater,
  Habit.teeth => t.habitTeeth,
  Habit.sleep => t.habitSleep,
  Habit.fruit => t.habitFruit,
  Habit.move => t.habitMove,
  Habit.rightHand => t.habitRightHand,
  Habit.chew => t.habitChew,
};

IconData habitIcon(Habit h) => switch (h) {
  Habit.washHands => MdIcons.handWash,
  Habit.water => MdIcons.water,
  Habit.teeth => MdIcons.sparkles,
  Habit.sleep => MdIcons.bed,
  Habit.fruit => MdIcons.nutrition,
  Habit.move => MdIcons.walk,
  Habit.rightHand => MdIcons.handRight,
  Habit.chew => MdIcons.restaurant,
};

/// Each line is a recording of its own (tracker G-07).
void sayHabit(LessonAudio audio, Habit h) {
  switch (h) {
    case Habit.washHands:
      audio.playPrompt('habitWashHands');
    case Habit.water:
      audio.playPrompt('habitWater');
    case Habit.teeth:
      audio.playPrompt('habitTeeth');
    case Habit.sleep:
      audio.playPrompt('habitSleep');
    case Habit.fruit:
      audio.playPrompt('habitFruit');
    case Habit.move:
      audio.playPrompt('habitMove');
    case Habit.rightHand:
      audio.playPrompt('habitRightHand');
    case Habit.chew:
      audio.playPrompt('habitChew');
  }
}

/// A saved day, as the family's language writes it, in the digits the app uses for it.
String dayWords(BuildContext context, String day) {
  final words = DateFormat.yMMMd(Localizations.localeOf(context).toLanguageTag()).format(dayDate(day));
  final plain = words.replaceAllMapped(RegExp('[٠-٩]'), (m) => '${m[0]!.codeUnitAt(0) - 0x660}');
  return mdDigits(plain, MdTheme.of(context).locale);
}

// The family's reward (Hg, 2026-12-23): after every three letters a child finishes, the
// app suggests a fruit for the parents to buy and one healthy habit to practise
// together. Nothing is sold and nothing is lost: a suggestion waits until a grown-up
// says the fruit was given.
import 'package:flutter/foundation.dart';

/// Letters, or steps of the later lessons, between one fruit and the next.
const stepsPerGift = 3;

/// Suggested in turn. A grown-up can pick another one.
enum Fruit { dates, banana, apple, orange, grapes, pomegranate, figs, watermelon }

/// Taught in turn, one with each fruit; the first is there from the start.
enum Habit { washHands, water, teeth, sleep, fruit, move, rightHand, chew }

@immutable
class Gift {
  const Gift({required this.number, required this.fruit, required this.steps, required this.earned, this.given});

  /// 1 for the child's first gift.
  final int number;
  final Fruit fruit;

  /// The ids of the levels that earned it.
  final List<String> steps;

  /// Days as 'YYYY-MM-DD'; [given] is null until a grown-up says the child had the fruit.
  final String earned;
  final String? given;

  Habit get habit => habitOf(number);

  Gift copyWith({Fruit? fruit, String? given}) =>
      Gift(number: number, fruit: fruit ?? this.fruit, steps: steps, earned: earned, given: given ?? this.given);

  Map<String, Object?> toJson() => {'n': number, 'fruit': fruit.name, 'steps': steps, 'earned': earned, if (given != null) 'given': given};

  factory Gift.fromJson(Map<String, dynamic> j) {
    final n = (j['n'] as num).toInt();
    return Gift(
      number: n,
      fruit: Fruit.values.asNameMap()[j['fruit']] ?? fruitOf(n),
      steps: [for (final s in j['steps'] as List? ?? const []) s as String],
      earned: j['earned'] as String,
      given: j['given'] as String?,
    );
  }
}

Fruit fruitOf(int giftNumber) => Fruit.values[(giftNumber - 1) % Fruit.values.length];

/// The first habit is known from the start, so gift 1 brings the second.
Habit habitOf(int giftNumber) => Habit.values[giftNumber % Habit.values.length];

/// The habits a child has been taught after [gifts] gifts, oldest first.
List<Habit> habitsAfter(int gifts) => Habit.values.take(gifts + 1).toList();

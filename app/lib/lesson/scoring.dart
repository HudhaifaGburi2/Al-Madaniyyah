// Stars count accuracy across a level, never speed (design system: StarRating).
// 3 = right on the first try in 90% of checked steps or more, 2 = 70% or more,
// 1 = finished. Finishing always gives at least 1.
int starsFor({required int firstTryRight, required int checked}) {
  if (checked <= 0) return 3;
  final ratio = firstTryRight / checked;
  if (ratio >= .9) return 3;
  if (ratio >= .7) return 2;
  return 1;
}

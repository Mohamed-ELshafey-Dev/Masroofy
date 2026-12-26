/// Computes a category's share of a total as a whole percentage.
///
/// Returns 0 when [totalMinor] is zero so empty months never divide by zero.
int analyticsPercent(int amountMinor, int totalMinor) {
  if (amountMinor <= 0 || totalMinor <= 0) return 0;
  final percent = ((amountMinor * 100) / totalMinor).round();
  return percent.clamp(0, 100);
}

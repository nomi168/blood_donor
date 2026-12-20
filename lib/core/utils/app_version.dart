/// Whether [installed] is older than [latest], compared number by number so
/// that 1.0.10 is newer than 1.0.9. False when [latest] isn't known, for
/// example without internet.
bool isUpdateNeeded(String installed, String? latest) {
  if (latest == null || latest.trim().isEmpty) return false;
  final List<int> mine = _numbers(installed);
  final List<int> theirs = _numbers(latest);
  for (int i = 0; i < mine.length || i < theirs.length; i++) {
    final int a = i < mine.length ? mine[i] : 0;
    final int b = i < theirs.length ? theirs[i] : 0;
    if (a != b) return a < b;
  }
  return false;
}

List<int> _numbers(String version) => [
      for (final part in version.split('+').first.split('.'))
        int.tryParse(part.trim()) ?? 0
    ];

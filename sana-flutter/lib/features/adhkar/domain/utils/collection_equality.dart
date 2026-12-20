/// Order-sensitive list equality for pure-Dart domain types, which cannot
/// import Flutter's foundation `listEquals`.
bool listsEqual<T>(List<T>? first, List<T>? second) {
  if (identical(first, second)) return true;
  if (first == null || second == null || first.length != second.length) {
    return false;
  }
  for (var index = 0; index < first.length; index++) {
    if (first[index] != second[index]) return false;
  }
  return true;
}

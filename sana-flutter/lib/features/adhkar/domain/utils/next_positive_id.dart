/// Returns the next positive integer id (max existing + 1, or 1 when empty).
int nextPositiveId(Iterable<int> ids) {
  var maxId = 0;
  for (final id in ids) {
    if (id > maxId) maxId = id;
  }
  return maxId + 1;
}

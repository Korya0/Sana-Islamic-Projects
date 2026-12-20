/// The next free positive id above every id in [ids] (1 when empty).
int nextPositiveId(Iterable<int> ids) {
  var next = 1;
  for (final id in ids) {
    if (id >= next) next = id + 1;
  }
  return next;
}

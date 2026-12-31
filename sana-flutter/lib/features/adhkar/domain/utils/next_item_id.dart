/// The next free id for a user-added item, above every numeric id in [ids]
/// (`'1'` when none are numeric). Bundled ids (`hisn-001`, ...) are not
/// numeric, so user-added ids never collide with them.
String nextItemId(Iterable<String> ids) {
  var next = 1;
  for (final id in ids) {
    final value = int.tryParse(id);
    if (value != null && value >= next) next = value + 1;
  }
  return '$next';
}

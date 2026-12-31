import 'package:sana/features/adhkar/domain/constants/adhkar_limits.dart';

/// Tolerant JSON field readers shared by the persisted adhkar models:
/// mistyped shapes fall back instead of throwing, so a partly corrupted
/// payload still yields usable data (spec Part 5).

/// [value] as an int when it is a JSON number, else null.
int? intOrNull(Object? value) => value is num ? value.toInt() : null;

/// [value] as a strict int (no fractional coercion), else null.
int? strictIntOrNull(Object? value) => value is int ? value : null;

/// [value] as a positive strict int, else null.
int? positiveStrictIntOrNull(Object? value) {
  final parsed = strictIntOrNull(value);
  return parsed != null && parsed > 0 ? parsed : null;
}

/// [value] as an int, or [fallback] when it is not a JSON number.
int intOrDefault(Object? value, int fallback) => intOrNull(value) ?? fallback;

/// [value] clamped to the shared counting range 0..countCap.
int clampedCount(int value) => value.clamp(0, AdhkarLimits.countCap);

/// [value] as a string, or empty when it is not one.
String stringOrEmpty(Object? value) => value is String ? value : '';

/// [value] as a string, or null when it is not one.
String? stringOrNull(Object? value) => value is String ? value : null;

/// [value] as a bool, or [fallback] when it is not one.
bool boolOrDefault(Object? value, bool fallback) =>
    value is bool ? value : fallback;

/// Parses the map entries of a JSON list, skipping non-maps and entries
/// whose parser returns null. A non-list [raw] yields an empty list.
List<T> parseObjectList<T>(
  Object? raw,
  T? Function(Map<String, dynamic> json) parse,
) {
  if (raw is! List) return const [];
  final result = <T>[];
  for (final entry in raw) {
    if (entry is! Map) continue;
    final parsed = parse(entry.cast<String, dynamic>());
    if (parsed != null) result.add(parsed);
  }
  return result;
}

/// The numeric entries of a JSON list as ints, or null when [raw] is not
/// a list.
List<int>? intListOrNull(Object? raw) {
  if (raw is! List) return null;
  return [
    for (final entry in raw)
      if (entry is num) entry.toInt(),
  ];
}

/// Whether a persisted dhikr entry is usable: a positive id and some text.
/// Entries without either are skipped on read.
bool isUsableItem(int id, String text) => id > 0 && text.trim().isNotEmpty;

/// Whether a persisted adhkar entry with a string id is usable: a non-empty
/// id and some text. Entries without either are skipped on read.
bool isUsableStringItem(String id, String text) =>
    id.trim().isNotEmpty && text.trim().isNotEmpty;

/// [raw] as a non-empty id string: a trimmed string, or an old positive
/// integer id converted to its string form (`7` -> `'7'`); null otherwise.
String? idString(Object? raw) {
  if (raw is String) {
    final trimmed = raw.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
  if (raw is int && raw > 0) return '$raw';
  return null;
}

/// The id entries of a JSON list as strings (old integer ids convert to
/// their string form), or null when [raw] is not a list.
List<String>? stringListOrNull(Object? raw) {
  if (raw is! List) return null;
  final result = <String>[];
  for (final entry in raw) {
    final id = idString(entry);
    if (id != null) result.add(id);
  }
  return result;
}

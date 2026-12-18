import 'package:flutter_test/flutter_test.dart';

import 'package:sana/features/adhkar/domain/constants/adhkar_notification.dart';

void main() {
  test('a payload round-trips to its category key', () {
    expect(
      AdhkarNotification.categoryKeyFrom(
        AdhkarNotification.payloadFor('morning_evening'),
      ),
      'morning_evening',
    );
  });

  test('foreign or empty payloads yield no key', () {
    expect(AdhkarNotification.categoryKeyFrom(null), isNull);
    expect(AdhkarNotification.categoryKeyFrom(''), isNull);
    expect(AdhkarNotification.categoryKeyFrom('tasbeeh/x'), isNull);
    expect(AdhkarNotification.categoryKeyFrom('adhkar/'), isNull);
  });
}

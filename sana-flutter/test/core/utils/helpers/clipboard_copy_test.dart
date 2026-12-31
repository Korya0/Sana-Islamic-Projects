import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/utils/helpers/clipboard_copy.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final calls = <MethodCall>[];

  void mockClipboard({Object? error}) {
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      calls.add(call);
      if (error != null) throw error;
      return null;
    });
  }

  setUp(calls.clear);

  tearDown(
    () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
  );

  test('copies the text and reports success', () async {
    mockClipboard();

    final copied = await copyTextToClipboard('سبحان الله');

    expect(copied, isTrue);
    expect(calls.single.method, 'Clipboard.setData');
    expect(calls.single.arguments, {'text': 'سبحان الله'});
  });

  test('a platform failure reports failure instead of throwing', () async {
    mockClipboard(
      error: PlatformException(code: 'unavailable', message: 'no clipboard'),
    );

    final copied = await copyTextToClipboard('سبحان الله');

    expect(copied, isFalse);
  });
}

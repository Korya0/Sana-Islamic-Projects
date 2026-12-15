import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:sana/app.dart';
import 'package:sana/core/app_initializer.dart';

// Launch smoke test through the real bootstrap (run on a device/emulator).
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('app launches to placeholder home', (tester) async {
    await AppInitializer.initialize();
    await tester.pumpWidget(const App());
    await tester.pumpAndSettle();

    expect(find.text('سَـنَـا'), findsOneWidget);
  });
}

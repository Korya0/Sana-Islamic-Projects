import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:sana/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('app launches to home', (tester) async {
    app.main();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('سَـنَـا'), findsOneWidget);
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:tuklasanon2d/main.dart';

void main() {
  testWidgets('App launches smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const TuklasanonApp());

    // Verify that the app loads without errors
    expect(find.text('TUKLASANON'), findsOneWidget);
  });
}

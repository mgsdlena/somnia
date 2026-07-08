// test/widget_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:somnia/main.dart';

void main() {
  testWidgets('Somnia App Load Test', (WidgetTester tester) async {
    // Menggunakan SomniaApp() bukan MyApp()
    await tester.pumpWidget(const SomniaApp());
    expect(find.byType(SomniaApp), findsOneWidget);
  });
}
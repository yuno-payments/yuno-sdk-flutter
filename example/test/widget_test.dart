import 'package:example/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows the example screen', (tester) async {
    await tester.pumpWidget(const ExampleApp());
    expect(find.text('Yuno SDK 2.0.0 example'), findsOneWidget);
  });
}

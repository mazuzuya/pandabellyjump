import 'package:flutter_test/flutter_test.dart';

import 'package:pandabelly/main.dart';

void main() {
  testWidgets('App starts without error', (WidgetTester tester) async {
    await tester.pumpWidget(const PandaBellyApp());
    expect(find.byType(PandaBellyApp), findsOneWidget);
  });
}

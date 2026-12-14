import 'package:flutter_test/flutter_test.dart';

import 'package:formcoach/app.dart';

void main() {
  testWidgets('Home lists both MVP exercises', (WidgetTester tester) async {
    await tester.pumpWidget(const FormCoachApp());
    expect(find.text('Squat'), findsOneWidget);
    expect(find.text('Push-up'), findsOneWidget);
  });
}

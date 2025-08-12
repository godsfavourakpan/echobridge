import 'package:echobridge/app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Login screen is displayed on startup',
      (WidgetTester tester) async {
    await tester.pumpWidget(const App());

    expect(find.text("Welcome Back!"), findsOneWidget);
    expect(find.text("Login"), findsOneWidget);

    expect(find.byType(TextField), findsNWidgets(2));
  });
}

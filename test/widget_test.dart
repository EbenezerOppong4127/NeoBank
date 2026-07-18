import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:neobanks/main.dart';

void main() {
  testWidgets('App launches to the landing screen', (WidgetTester tester) async {
    await tester.pumpWidget(const NeoBankApp());
    await tester.pump(const Duration(seconds: 2));

    expect(find.text('Open your account'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
  });
}

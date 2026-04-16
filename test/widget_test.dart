import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_rock_radio/main.dart';
import 'package:the_rock_radio/providers/providers.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      const AppProviders(
        child: RockRadioApp(),
      ),
    );
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:docdash/src/core/widgets/docdash_logo.dart';
import 'package:docdash/src/core/widgets/docdash_glass_card.dart';

void main() {
  testWidgets('DocDash core UI components render test', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              DocDashLogo(size: 60),
              DocDashGlassCard(child: Text('Test Card')),
            ],
          ),
        ),
      ),
    );

    expect(find.byType(DocDashLogo), findsOneWidget);
    expect(find.byType(DocDashGlassCard), findsOneWidget);
    expect(find.text('Test Card'), findsOneWidget);
  });
}

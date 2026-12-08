import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_app/pickiness_test_summary_page.dart';

void main() {
  testWidgets('summary displays score, filters, and quick win', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      const MaterialApp(home: PickinessTestSummaryPage()),
    );

    expect(find.text('Marriage Pickiness Score'), findsOneWidget);
    expect(find.text('72'), findsOneWidget);
    expect(find.text('Quite Selective'), findsOneWidget);
    expect(find.text('Minimum Height: 175cm'), findsOneWidget);
    expect(find.textContaining('increases your pool by 40%'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('summary lays out at desktop width without overflow', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      const MaterialApp(home: PickinessTestSummaryPage()),
    );

    expect(find.text('Top 3 Filters Shrinking Your Pool'), findsOneWidget);
    expect(find.text('Be Flexible, Be Blessed'), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });
}

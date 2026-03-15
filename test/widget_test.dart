import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roamvia/main.dart';

void main() {
  testWidgets('App renders RoamviA', (WidgetTester tester) async {
    await tester.pumpWidget(const RoamviAApp());
    expect(find.text('RoamviA'), findsWidgets);
  });
}

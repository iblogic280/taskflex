import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:todo_list/main.dart';

void main() {
  testWidgets('app launches successfully', (WidgetTester tester) async {
    await tester.pumpWidget(const TodoList());
    await tester.pumpAndSettle(const Duration(seconds: 3));

    expect(find.byType(MaterialApp), findsOneWidget);
  });
}

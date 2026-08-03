import 'package:flutter_test/flutter_test.dart';

import 'package:drag_and_drop/main.dart';

void main() {
  testWidgets('renders the drag-and-drop lists without crashing', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('List A'), findsOneWidget);
    expect(find.text('List B'), findsOneWidget);
    expect(find.text('Item 1'), findsOneWidget);
  });
}

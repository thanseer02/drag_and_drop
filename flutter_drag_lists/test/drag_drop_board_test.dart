import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_drag_lists/drag_drop_board.dart';

void main() {
  testWidgets('Item moves from one column to another',
      (WidgetTester tester) async {
    // 1. Setup the state and callbacks
    final List<String> column1 = ['Item A'];
    final List<String> column2 = [];

    int moveCount = 0;

    void onItemMoved(String item, int from, int to) {
      moveCount++;
      if (from == 0) {
        column1.remove(item);
      }
      if (to == 1) {
        column2.add(item);
      }
    }

    // 2. Build the widget
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              return DragDropBoard<String>(
                onItemMoved: (item, from, to) {
                  setState(() {
                    onItemMoved(item, from, to);
                  });
                },
                itemBuilder: (context, item) => Text(item),
                columns: [
                  DragDropColumn<String>(
                    key: const ValueKey('col_1'),
                    items: column1,
                  ),
                  DragDropColumn<String>(
                    key: const ValueKey('col_2'),
                    items: column2,
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );

    // Initial state check
    expect(find.text('Item A'), findsOneWidget);
    expect(column1.length, 1);
    expect(column2.length, 0);

    // 3. Perform the drag and drop
    final itemToDrag = find.text('Item A');

    // We find the second column's Drop area (DragTarget)
    final targetColumn = find.byType(DragTarget<DragItem<String>>).last;

    // Execute gesture
    await tester.drag(
      itemToDrag,
      const Offset(350, 0),
    ); // Drag it towards the right
    await tester.pumpAndSettle();

    // In Widget tests with Draggable/DragTarget, it's safer to use dragTo instead, but here we can manually
    // force an accept if drag offset is flaky, or we can use the gesture API.
    // Let's use tester.longPress and tester.moveTo for a more controlled drag.

    final TestGesture gesture =
        await tester.startGesture(tester.getCenter(itemToDrag));
    await tester.pump(
      const Duration(milliseconds: 500),
    ); // wait for long press (if needed)

    await gesture.moveTo(tester.getCenter(targetColumn));
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();

    // 4. Verify outcome
    expect(moveCount, 1);
    expect(column1.length, 0);
    expect(column2.length, 1);
    expect(column2.first, 'Item A');
  });
}

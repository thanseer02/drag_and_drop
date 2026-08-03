import 'package:flutter/material.dart';

import 'models/drag_drop_column.dart';
import 'models/drag_item.dart';

/// A callback triggered when an item is successfully dragged and dropped.
///
/// Provides the moved [item], the index of the column it came from ([fromColumnIndex]),
/// and the index of the column it was dropped into ([toColumnIndex]).
typedef OnItemMoved<T> = void Function(
  T item,
  int fromColumnIndex,
  int toColumnIndex,
);

/// A fully generic, production-ready drag-and-drop board.
///
/// This widget is stateless from its own perspective. It accepts a list of [columns],
/// renders them, and triggers [onItemMoved] when a user drags an item between columns.
/// The caller is responsible for updating the underlying state and rebuilding this widget.
class DragDropBoard<T> extends StatelessWidget {
  /// Creates a [DragDropBoard].
  const DragDropBoard({
    super.key,
    required this.columns,
    required this.onItemMoved,
    required this.itemBuilder,
    this.feedbackBuilder,
    this.placeholderBuilder,
    this.columnWidth = 300.0,
    this.columnSpacing = 16.0,
  });

  /// The list of columns to display on the board.
  final List<DragDropColumn<T>> columns;

  /// Callback triggered when an item is moved to a new column.
  final OnItemMoved<T> onItemMoved;

  /// The default builder for rendering an item.
  /// Can be overridden on a per-column basis.
  final Widget Function(BuildContext context, T item) itemBuilder;

  /// The default builder for the drag feedback widget.
  /// Can be overridden on a per-column basis.
  final Widget Function(BuildContext context, T item)? feedbackBuilder;

  /// The default builder for the placeholder left behind during a drag.
  /// Can be overridden on a per-column basis.
  final Widget Function(BuildContext context, T item)? placeholderBuilder;

  /// The fixed width of each column.
  final double columnWidth;

  /// The horizontal spacing between columns.
  final double columnSpacing;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: List.generate(columns.length, (index) {
          final column = columns[index];
          return Padding(
            padding: EdgeInsets.only(
              right: index < columns.length - 1 ? columnSpacing : 0,
            ),
            // RepaintBoundary isolates redraws when hovering over this column
            child: RepaintBoundary(
              child: _DragDropColumnView<T>(
                key: column.key,
                columnIndex: index,
                column: column,
                boardItemBuilder: itemBuilder,
                boardFeedbackBuilder: feedbackBuilder,
                boardPlaceholderBuilder: placeholderBuilder,
                onItemMoved: onItemMoved,
                width: columnWidth,
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _DragDropColumnView<T> extends StatelessWidget {
  const _DragDropColumnView({
    super.key,
    required this.columnIndex,
    required this.column,
    required this.boardItemBuilder,
    this.boardFeedbackBuilder,
    this.boardPlaceholderBuilder,
    required this.onItemMoved,
    required this.width,
  });

  final int columnIndex;
  final DragDropColumn<T> column;
  final Widget Function(BuildContext context, T item) boardItemBuilder;
  final Widget Function(BuildContext context, T item)? boardFeedbackBuilder;
  final Widget Function(BuildContext context, T item)? boardPlaceholderBuilder;
  final OnItemMoved<T> onItemMoved;
  final double width;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: DragTarget<DragItem<T>>(
        onWillAcceptWithDetails: (details) {
          // Accept drops from any column, even this one (handled as no-op later)
          return true;
        },
        onAcceptWithDetails: (details) {
          final dragItem = details.data;
          
          // No-op if dropped on the exact same column
          if (dragItem.sourceColumnIndex == columnIndex) {
            return;
          }

          onItemMoved(dragItem.data, dragItem.sourceColumnIndex, columnIndex);
        },
        builder: (context, candidateItems, rejectedItems) {
          final isHovered = candidateItems.isNotEmpty;

          return AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeInOut,
            decoration: BoxDecoration(
              color: isHovered
                  ? Theme.of(context).focusColor.withOpacity(0.1)
                  : Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isHovered
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).dividerColor,
                width: isHovered ? 2 : 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (column.title != null)
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: column.title!,
                  ),
                const Divider(height: 1),
                Flexible(
                  child: column.items.isEmpty
                      ? _buildEmptyState(context)
                      : ListView.builder(
                          shrinkWrap: true,
                          padding: const EdgeInsets.all(8.0),
                          itemCount: column.items.length,
                          itemBuilder: (context, index) {
                            final item = column.items[index];
                            final itemKey = ValueKey(item);
                            
                            return _DraggableItemWrapper<T>(
                              key: itemKey,
                              item: item,
                              itemKey: itemKey,
                              columnIndex: columnIndex,
                              itemBuilder: column.itemBuilder ?? boardItemBuilder,
                              feedbackBuilder: column.feedbackBuilder ?? boardFeedbackBuilder,
                              placeholderBuilder: column.placeholderBuilder ?? boardPlaceholderBuilder,
                            );
                          },
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    if (column.emptyStateBuilder != null) {
      return Padding(
        padding: const EdgeInsets.all(16.0),
        child: column.emptyStateBuilder!(context),
      );
    }
    return const Padding(
      padding: EdgeInsets.all(32.0),
      child: Center(
        child: Text(
          'Empty',
          style: TextStyle(color: Colors.grey),
        ),
      ),
    );
  }
}

class _DraggableItemWrapper<T> extends StatelessWidget {
  const _DraggableItemWrapper({
    super.key,
    required this.item,
    required this.itemKey,
    required this.columnIndex,
    required this.itemBuilder,
    this.feedbackBuilder,
    this.placeholderBuilder,
  });

  final T item;
  final Key itemKey;
  final int columnIndex;
  final Widget Function(BuildContext context, T item) itemBuilder;
  final Widget Function(BuildContext context, T item)? feedbackBuilder;
  final Widget Function(BuildContext context, T item)? placeholderBuilder;

  @override
  Widget build(BuildContext context) {
    final dragItem = DragItem<T>(
      data: item,
      key: itemKey,
      sourceColumnIndex: columnIndex,
    );

    final child = itemBuilder(context, item);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Semantics(
        label: 'Draggable item',
        button: true,
        child: Draggable<DragItem<T>>(
          data: dragItem,
          feedback: Material(
            elevation: 8,
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            child: feedbackBuilder?.call(context, item) ?? child,
          ),
          childWhenDragging: placeholderBuilder?.call(context, item) ??
              Opacity(
                opacity: 0.3,
                child: child,
              ),
          child: child,
        ),
      ),
    );
  }
}

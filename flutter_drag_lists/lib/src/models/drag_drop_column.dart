import 'package:flutter/widgets.dart';

/// Represents a single column in the [DragDropBoard].
///
/// Contains the list of [items], the column's [title], and optional custom builders.
@immutable
class DragDropColumn<T> {
  /// Creates a [DragDropColumn].
  ///
  /// Provide a unique [key] to ensure proper element recycling when columns reorder.
  const DragDropColumn({
    required this.key,
    required this.items,
    this.title,
    this.itemBuilder,
    this.feedbackBuilder,
    this.placeholderBuilder,
    this.emptyStateBuilder,
  });

  /// Unique identifier for this column.
  final Key key;

  /// The list of items currently in this column.
  final List<T> items;

  /// An optional title widget displayed at the top of the column.
  final Widget? title;

  /// Optional builder for rendering each item in the column.
  /// If provided, this overrides the board-level builder.
  final Widget Function(BuildContext context, T item)? itemBuilder;

  /// Optional builder for rendering the drag feedback (the widget that follows the pointer).
  /// If provided, this overrides the board-level feedback builder.
  final Widget Function(BuildContext context, T item)? feedbackBuilder;

  /// Optional builder for rendering the placeholder left behind when an item is being dragged.
  /// If provided, this overrides the board-level placeholder builder.
  final Widget Function(BuildContext context, T item)? placeholderBuilder;

  /// Optional builder to display when the column is empty.
  final Widget Function(BuildContext context)? emptyStateBuilder;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is DragDropColumn<T> &&
        other.key == key &&
        listEquals(other.items, items) &&
        other.title == title;
  }

  @override
  int get hashCode => Object.hash(key, items, title);

  /// Helper to check deep list equality.
  bool listEquals(List<T> a, List<T> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

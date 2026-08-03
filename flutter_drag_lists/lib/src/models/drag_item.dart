import 'package:flutter/foundation.dart';

/// Represents an item being dragged within the drag-and-drop board.
///
/// Holds the actual [data] of type [T], along with identity and origin tracking
/// to safely resolve drops even if duplicate data items exist.
@immutable
class DragItem<T> {
  /// Creates a [DragItem] containing the [data], unique [key], and the [sourceColumnIndex].
  const DragItem({
    required this.data,
    required this.key,
    required this.sourceColumnIndex,
  });

  /// The underlying data of the dragged item.
  final T data;

  /// A unique identifier for this specific item instance.
  /// Used to differentiate between items with identical [data].
  final Key key;

  /// The index of the column this item originated from.
  final int sourceColumnIndex;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is DragItem<T> &&
        other.data == data &&
        other.key == key &&
        other.sourceColumnIndex == sourceColumnIndex;
  }

  @override
  int get hashCode => Object.hash(data, key, sourceColumnIndex);
}

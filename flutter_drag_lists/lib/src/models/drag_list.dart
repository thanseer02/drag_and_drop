/// Represents a single list in the drag-and-drop framework.
///
/// A [DragList] contains a unique identifier, an optional title,
/// and a generic list of [items].
class DragList<T> {
  /// Creates a [DragList].
  ///
  /// The [id] must be unique across all lists in the [DragListsController].
  DragList({
    required this.id,
    required this.items,
    this.title,
  });

  /// The unique identifier for this list.
  final String id;

  /// The items contained in this list.
  final List<T> items;

  /// An optional title or header data for this list.
  final String? title;

  /// Creates a copy of this list with the given fields replaced with the new values.
  DragList<T> copyWith({
    String? id,
    List<T>? items,
    String? title,
  }) {
    return DragList<T>(
      id: id ?? this.id,
      items: items ?? this.items,
      title: title ?? this.title,
    );
  }
}

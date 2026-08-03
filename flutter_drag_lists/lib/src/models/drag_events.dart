/// Typedefs for various drag and drop callbacks to keep the API clean.

/// Called when an item drag starts.
typedef OnDragStarted<T> = void Function(T item, String fromListId, int fromIndex);

/// Called when an item drag is updated.
typedef OnDragUpdated<T> = void Function(T item);

/// Called when an item drag ends (either accepted or rejected).
typedef OnDragEnded<T> = void Function(T item);

/// Called when an item drag is cancelled (e.g. dropped in invalid area).
typedef OnDragCancelled<T> = void Function(T item);

/// Called to determine if a list will accept a dragged item.
/// Returns true to accept, false to reject.
typedef OnWillAccept<T> = bool Function(T item, String toListId);

/// Called when an item is accepted into a new list.
typedef OnAccept<T> = void Function(T item, String toListId, int toIndex);

/// Called when an item is moved within the same list or to a new list.
typedef OnMove<T> = void Function(
  T item,
  String fromListId,
  int fromIndex,
  String toListId,
  int toIndex,
);

/// Called when an item is reordered within the same list.
typedef OnReorder<T> = void Function(
  T item,
  String listId,
  int oldIndex,
  int newIndex,
);

/// Called when a new item is added to a list from outside the current lists.
typedef OnItemAdded<T> = void Function(T item, String listId, int index);

/// Called when an item is removed from a list (and not added to another).
typedef OnItemRemoved<T> = void Function(T item, String listId, int index);

/// Called whenever the contents of a list change.
typedef OnListChanged<T> = void Function(String listId, List<T> items);

/// Called when a drag and drop operation is fully completed.
typedef OnDropCompleted<T> = void Function();

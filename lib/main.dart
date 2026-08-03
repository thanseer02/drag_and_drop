import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const MyHomePage(title: 'Drag and Drop'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  late final ValueNotifier<List<String>> _items1;
  late final ValueNotifier<List<String>> _items2;

  @override
  void initState() {
    super.initState();
    _items1 = ValueNotifier<List<String>>([
      'Item 1',
      'Item 2',
      'Item 3',
      'Item 4',
    ]);
    _items2 = ValueNotifier<List<String>>(<String>[]);
  }

  @override
  void dispose() {
    _items1.dispose();
    _items2.dispose();
    super.dispose();
  }

  void _moveItem(String item, {required bool fromListA}) {
    if (fromListA) {
      final nextA = List<String>.from(_items1.value)..remove(item);
      final nextB = List<String>.from(_items2.value);
      if (!nextB.contains(item)) {
        nextB.add(item);
      }
      _items1.value = nextA;
      _items2.value = nextB;
    } else {
      final nextB = List<String>.from(_items2.value)..remove(item);
      final nextA = List<String>.from(_items1.value);
      if (!nextA.contains(item)) {
        nextA.add(item);
      }
      _items2.value = nextB;
      _items1.value = nextA;
    }
  }

  Widget _buildListPanel(
    ValueNotifier<List<String>> notifier,
    String title,
    bool moveToListA,
  ) {
    return ValueListenableBuilder<List<String>>(
      valueListenable: notifier,
      builder: (context, items, _) {
        return _ListColumn(
          key: ValueKey(title),
          items: items,
          title: title,
          onItemDropped: (item) => _moveItem(item, fromListA: moveToListA),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 700;
            return Padding(
              padding: const EdgeInsets.all(12),
              child: isWide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: _buildListPanel(_items1, 'List A', false),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildListPanel(_items2, 'List B', true),
                        ),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: _buildListPanel(_items1, 'List A', false),
                        ),
                        const SizedBox(height: 12),
                        Expanded(
                          child: _buildListPanel(_items2, 'List B', true),
                        ),
                      ],
                    ),
            );
          },
        ),
      ),
    );
  }
}

class _ListColumn extends StatelessWidget {
  final String title;
  final List<String> items;
  final ValueChanged<String> onItemDropped;

  const _ListColumn({
    super.key,
    required this.items,
    required this.onItemDropped,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return DragTarget<DragItem>(
      onWillAcceptWithDetails: (details) => details.data.source != title,
      onAcceptWithDetails: (details) => onItemDropped(details.data.item),
      builder: (context, candidateData, rejectedData) {
        final isHovering = candidateData.isNotEmpty;

        return Container(
          decoration: BoxDecoration(
            color: isHovering ? Colors.green.shade100 : Colors.white,
            border: Border.all(
              color: isHovering ? Colors.green : Colors.blue,
              width: 2,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 16, bottom: 8),
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Expanded(
                child: items.isEmpty
                    ? const Center(
                        child: Padding(
                          padding: EdgeInsets.all(12),
                          child: Text('No items'),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(8.0),
                        itemCount: items.length,
                        itemBuilder: (context, index) {
                          final item = items[index];
                          return Padding(
                            key: ValueKey(item),
                            padding: const EdgeInsets.symmetric(vertical: 4.0),
                            child: _DraggableItem(item: item, source: title),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DraggableItem extends StatelessWidget {
  final String item;
  final String source;

  const _DraggableItem({required this.item, required this.source});

  @override
  Widget build(BuildContext context) {
    return LongPressDraggable<DragItem>(
      data: DragItem(item: item, source: source),
      feedback: Material(
        elevation: 4,
        borderRadius: BorderRadius.circular(8.0),
        child: _ContainerText(item: item, color: Colors.white),
      ),
      childWhenDragging: _ContainerText(item: item, color: Colors.transparent),
      child: _ContainerText(item: item, color: Colors.white),
    );
  }
}

class _ContainerText extends StatelessWidget {
  final Color color;
  final String item;

  const _ContainerText({required this.item, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 2),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      constraints: const BoxConstraints(minHeight: 48),
      decoration: BoxDecoration(
        color: color,
        border: Border.all(color: Colors.black54),
        borderRadius: BorderRadius.circular(8.0),
      ),
      child: Text(
        item,
        style: const TextStyle(fontSize: 18),
        overflow: TextOverflow.ellipsis,
        maxLines: 2,
        textAlign: TextAlign.center,
      ),
    );
  }
}

@immutable
class DragItem {
  final String item;
  final String source;

  const DragItem({required this.item, required this.source});

  @override
  bool operator ==(Object other) =>
      other is DragItem && other.item == item && other.source == source;

  @override
  int get hashCode => Object.hash(item, source);
}

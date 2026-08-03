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
      ),
      home: const MyHomePage(title: 'Drag and Drop '),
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
  final List<String> _items1 = ['Item 1', 'Item 2', 'Item 3', 'Item 4'];
  final List<String> _items2 = <String>[];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: _ListBuilder(
                items: _items1,
                title: 'List A',
                onItemSelected: (item) => _movementLogic(item, true),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _ListBuilder(
                items: _items2,
                title: 'List B',
                onItemSelected: (item) => _movementLogic(item, false),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _movementLogic(String item, bool isFromListA) {
    setState(() {
      if (!isFromListA) {
        _items1.remove(item);
        _items2.add(item);
      } else {
        _items2.remove(item);
        _items1.add(item);
      }
    });
  }
}

class _ListBuilder extends StatelessWidget {
  final String title;
  final List<String> items;
  final Function(String) onItemSelected;

  const _ListBuilder({
    required this.items,
    required this.onItemSelected,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return DragTarget<DragItem>(
      onAcceptWithDetails: (details) => onItemSelected(details.data.item),

      builder:
          (
            BuildContext context,
            List<Object?> candidateData,
            List<dynamic> rejectedData,
          ) => Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.blue, width: 2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(height: 20),
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  ...items.map(
                    (item) => Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: LongPressDraggable<DragItem>(
                        data: DragItem(item: item, source: title),
                        feedback: Material(
                          child: _ContainerText(
                            item: item,
                            color: Colors.white,
                          ),
                        ),
                        childWhenDragging: _ContainerText(
                          item: item,
                          color: Colors.transparent,
                        ),
                        child: _ContainerText(item: item, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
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
      padding: const EdgeInsets.all(15),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        border: Border.all(color: Colors.black),
        borderRadius: BorderRadius.circular(8.0),
      ),
      child: Text(item, style: const TextStyle(fontSize: 20)),
    );
  }
}

class DragItem {
  final String item;
  final String source;

  DragItem({required this.item, required this.source});
}

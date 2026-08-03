import 'package:flutter/material.dart';
import 'package:flutter_drag_lists/drag_drop_board.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Drag Drop Board Example',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const ExampleBoardScreen(),
    );
  }
}

class ExampleBoardScreen extends StatefulWidget {
  const ExampleBoardScreen({super.key});

  @override
  State<ExampleBoardScreen> createState() => _ExampleBoardScreenState();
}

class _ExampleBoardScreenState extends State<ExampleBoardScreen> {
  // Our underlying state: Lists of tasks
  final List<String> _todo = ['Buy milk', 'Walk the dog', 'Do laundry'];
  final List<String> _inProgress = ['Write code'];
  final List<String> _done = [];

  void _onItemMoved(String item, int fromColumnIndex, int toColumnIndex) {
    setState(() {
      // 1. Remove from source
      if (fromColumnIndex == 0) _todo.remove(item);
      if (fromColumnIndex == 1) _inProgress.remove(item);
      if (fromColumnIndex == 2) _done.remove(item);

      // 2. Add to destination
      if (toColumnIndex == 0) _todo.add(item);
      if (toColumnIndex == 1) _inProgress.add(item);
      if (toColumnIndex == 2) _done.add(item);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kanban Board'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: DragDropBoard<String>(
            onItemMoved: _onItemMoved,
            itemBuilder: (context, item) {
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 4),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(item),
                ),
              );
            },
            columns: [
              DragDropColumn<String>(
                key: const ValueKey('todo_col'),
                title: const Text('TODO', style: TextStyle(fontWeight: FontWeight.bold)),
                items: _todo,
              ),
              DragDropColumn<String>(
                key: const ValueKey('in_progress_col'),
                title: const Text('IN PROGRESS', style: TextStyle(fontWeight: FontWeight.bold)),
                items: _inProgress,
              ),
              DragDropColumn<String>(
                key: const ValueKey('done_col'),
                title: const Text('DONE', style: TextStyle(fontWeight: FontWeight.bold)),
                items: _done,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

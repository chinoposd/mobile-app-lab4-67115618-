import 'package:flutter/material.dart';
import '../models/task.dart';

class AddScreen extends StatelessWidget {
  const AddScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add · 67115618')),
      body: TextField(
        textInputAction: TextInputAction.done,
        onSubmitted: (text) {
          final t = text.trim();
          if (t.isEmpty) return;
          Navigator.pop<Task>(context, Task(t));
        },
      ),
    );
  }
}

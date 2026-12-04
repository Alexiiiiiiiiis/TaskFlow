import 'package:flutter/material.dart';

import '../models/task.dart';
import '../widgets/task_tile.dart';

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key});

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  final List<Task> _tasks = [
    Task(
      id: '1',
      title: 'Maquetter les écrans',
      priority: Priority.high,
      dueDate: DateTime(2026, 12, 1),
    ),
    Task(
      id: '2',
      title: 'Écrire le modèle de données',
      description: 'Classe Task, énumérations et copyWith',
      priority: Priority.medium,
      status: TaskStatus.done,
      dueDate: DateTime(2026, 12, 5),
    ),
    Task(
      id: '3',
      title: 'Préparer la démo',
      priority: Priority.low,
      dueDate: DateTime(2026, 12, 20),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('TaskFlow'),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: _tasks.isEmpty
          ? const Center(child: Text('Aucune tâche pour le moment'))
          : ListView.builder(
              itemCount: _tasks.length,
              itemBuilder: (context, index) => TaskTile(task: _tasks[index]),
            ),
    );
  }
}

import 'package:flutter/material.dart';

import '../models/task.dart';
import '../widgets/task_tile.dart';
import 'task_form_screen.dart';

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

  /// Ouvre le formulaire : création si [task] est null, sinon modification.
  Future<void> _openForm([Task? task]) async {
    final Task? result = await Navigator.push<Task>(
      context,
      MaterialPageRoute(builder: (context) => TaskFormScreen(task: task)),
    );
    if (result == null) return; // retour sans enregistrer

    setState(() {
      final int index = _tasks.indexWhere((t) => t.id == result.id);
      if (index == -1) {
        _tasks.add(result);
      } else {
        _tasks[index] = result;
      }
    });
  }

  void _deleteTask(Task task) {
    setState(() {
      _tasks.removeWhere((t) => t.id == task.id);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Tâche supprimée')),
    );
  }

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
              itemBuilder: (context, index) {
                final Task task = _tasks[index];
                return Dismissible(
                  key: ValueKey(task.id), // l'id, jamais l'index
                  direction: DismissDirection.endToStart,
                  background: Container(
                    color: Colors.red,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 16),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  onDismissed: (direction) => _deleteTask(task),
                  child: TaskTile(
                    task: task,
                    onTap: () => _openForm(task),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(),
        tooltip: 'Nouvelle tâche',
        child: const Icon(Icons.add),
      ),
    );
  }
}

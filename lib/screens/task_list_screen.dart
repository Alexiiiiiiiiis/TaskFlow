import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/task.dart';
import '../providers/task_provider.dart';
import '../widgets/task_tile.dart';
import 'task_form_screen.dart';

class TaskListScreen extends StatelessWidget {
  const TaskListScreen({super.key});

  /// Ouvre le formulaire : création si [task] est null, sinon modification.
  Future<void> _openForm(BuildContext context, [Task? task]) async {
    final Task? result = await Navigator.push<Task>(
      context,
      MaterialPageRoute(builder: (context) => TaskFormScreen(task: task)),
    );
    if (result == null || !context.mounted) return;

    final TaskProvider provider = context.read<TaskProvider>();
    if (task == null) {
      provider.add(result);
    } else {
      provider.update(result);
    }
  }

  void _deleteTask(BuildContext context, Task task) {
    context.read<TaskProvider>().remove(task.id);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Tâche supprimée')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Task> tasks = context.watch<TaskProvider>().tasks;

    return Scaffold(
      appBar: AppBar(
        title: const Text('TaskFlow'),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: tasks.isEmpty
          ? const Center(child: Text('Aucune tâche pour le moment'))
          : ListView.builder(
              itemCount: tasks.length,
              itemBuilder: (context, index) {
                final Task task = tasks[index];
                return Dismissible(
                  key: ValueKey(task.id), // l'id, jamais l'index
                  direction: DismissDirection.endToStart,
                  background: Container(
                    color: Colors.red,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 16),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  onDismissed: (direction) => _deleteTask(context, task),
                  child: TaskTile(
                    task: task,
                    onTap: () => _openForm(context, task),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(context),
        tooltip: 'Nouvelle tâche',
        child: const Icon(Icons.add),
      ),
    );
  }
}

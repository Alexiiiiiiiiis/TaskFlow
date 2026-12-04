import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/task.dart';
import '../providers/task_provider.dart';
import '../widgets/progress_header.dart';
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
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Tâche supprimée')));
  }

  /// Rangée de filtres : Toutes, À faire, En cours, Terminé.
  Widget _buildFilters(BuildContext context) {
    final TaskProvider provider = context.watch<TaskProvider>();
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          ChoiceChip(
            label: const Text('Toutes'),
            selected: provider.filter == null,
            onSelected: (_) => provider.setFilter(null),
          ),
          for (final TaskStatus status in TaskStatus.values)
            Padding(
              padding: const EdgeInsets.only(left: 8),
              child: ChoiceChip(
                label: Text(status.label),
                selected: provider.filter == status,
                onSelected: (_) => provider.setFilter(status),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildList(BuildContext context, List<Task> tasks) {
    if (tasks.isEmpty) {
      return const Center(child: Text('Aucune tâche pour le moment'));
    }
    return ListView.builder(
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
          child: TaskTile(task: task, onTap: () => _openForm(context, task)),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final TaskProvider provider = context.watch<TaskProvider>();
    final List<Task> tasks = provider.tasks;

    return Scaffold(
      appBar: AppBar(
        title: const Text('TaskFlow'),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                const ProgressHeader(),
                _buildFilters(context),
                Expanded(child: _buildList(context, tasks)),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(context),
        tooltip: 'Nouvelle tâche',
        child: const Icon(Icons.add),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../app_routes.dart';
import '../models/task.dart';
import '../providers/task_provider.dart';
import '../widgets/priority_dot.dart';

class TaskDetailScreen extends StatelessWidget {
  final String taskId;

  const TaskDetailScreen({super.key, required this.taskId});

  Future<void> _edit(BuildContext context, Task task) async {
    final Task? result = await Navigator.pushNamed<Task>(
      context,
      AppRoutes.form,
      arguments: task,
    );
    if (result == null || !context.mounted) return;
    context.read<TaskProvider>().update(result);
  }

  Future<void> _delete(BuildContext context, Task task) async {
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Supprimer la tâche ?'),
        content: Text('« ${task.title} » sera définitivement supprimée.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    // annulé, ou clic en dehors (null)
    if (ok != true || !context.mounted) return;

    // On récupère provider et messenger avant de quitter l'écran
    final TaskProvider provider = context.read<TaskProvider>();
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    Navigator.pop(context);
    final int index = provider.remove(task.id);
    messenger.showSnackBar(
      SnackBar(
        content: const Text('Tâche supprimée'),
        action: SnackBarAction(
          label: 'Annuler',
          onPressed: () => provider.restore(task, index),
        ),
      ),
    );
  }

  Widget infoRow(IconData icon, String label, String value, {Color? color}) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: color),
      title: Text(label),
      trailing: Text(value, style: TextStyle(fontSize: 16, color: color)),
    );
  }

  @override
  Widget build(BuildContext context) {
    // On relit la tâche dans le provider : l'écran se met à jour tout seul
    final Task? task = context.watch<TaskProvider>().findById(taskId);

    if (task == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Détail'),
          centerTitle: true,
          backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        ),
        body: const Center(child: Text('Cette tâche n\'existe plus')),
      );
    }

    final TextTheme textTheme = Theme.of(context).textTheme;
    final ColorScheme colors = Theme.of(context).colorScheme;
    final String dueDate = DateFormat('dd/MM/yyyy').format(task.dueDate);
    final bool hasDescription = task.description.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Détail'),
        centerTitle: true,
        backgroundColor: colors.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete),
            tooltip: 'Supprimer',
            onPressed: () => _delete(context, task),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              PriorityDot(task: task, radius: 24),
              const SizedBox(width: 16),
              Text(
                'Priorité ${task.priority.label.toLowerCase()}',
                style: textTheme.titleMedium,
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text(task.title, style: textTheme.headlineSmall),
          const Divider(height: 32),
          infoRow(Icons.flag_outlined, 'Statut', task.status.label),
          infoRow(
            Icons.event,
            'Échéance',
            dueDate,
            color: task.isOverdue ? colors.error : null,
          ),
          const Divider(height: 32),
          Text('Description', style: textTheme.titleSmall),
          const SizedBox(height: 8),
          Text(
            hasDescription ? task.description : 'Pas de description',
            style: TextStyle(
              fontStyle: hasDescription ? null : FontStyle.italic,
              color: hasDescription ? null : colors.outline,
            ),
          ),
          const SizedBox(height: 32),
          OutlinedButton.icon(
            onPressed: () => context.read<TaskProvider>().changeStatus(task),
            icon: const Icon(Icons.sync),
            label: Text('Passer à « ${task.status.next.label} »'),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () => _edit(context, task),
            icon: const Icon(Icons.edit),
            label: const Text('Modifier'),
          ),
        ],
      ),
    );
  }
}

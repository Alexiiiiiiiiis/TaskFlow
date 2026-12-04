import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/task.dart';
import '../providers/task_provider.dart';
import 'priority_dot.dart';

class TaskTile extends StatelessWidget {
  final Task task;
  final VoidCallback? onTap;

  const TaskTile({super.key, required this.task, this.onTap});

  IconData statusIcon() {
    switch (task.status) {
      case TaskStatus.todo:
        return Icons.radio_button_unchecked;
      case TaskStatus.inProgress:
        return Icons.timelapse;
      case TaskStatus.done:
        return Icons.check_circle;
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final bool isDone = task.status == TaskStatus.done;
    final String dueDate = DateFormat('dd/MM/yyyy').format(task.dueDate);

    return ListTile(
      leading: PriorityDot(task: task),
      title: Text(
        task.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          decoration: isDone ? TextDecoration.lineThrough : null,
          color: isDone ? colors.outline : null,
        ),
      ),
      subtitle: Text(
        '${task.status.label} · échéance $dueDate',
        style: TextStyle(color: task.isOverdue ? colors.error : null),
      ),
      trailing: IconButton(
        // L'icône « rebondit » quand le statut change.
        // La clé est obligatoire : sans elle, Flutter croit que c'est la même
        // Icon et n'anime rien.
        icon: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          transitionBuilder: (child, animation) =>
              ScaleTransition(scale: animation, child: child),
          child: Icon(statusIcon(), key: ValueKey(task.status)),
        ),
        tooltip: 'Passer à « ${task.status.next.label} »',
        onPressed: () => context.read<TaskProvider>().changeStatus(task),
      ),
      onTap: onTap,
    );
  }
}

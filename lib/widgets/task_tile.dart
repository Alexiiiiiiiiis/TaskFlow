import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/task.dart';

class TaskTile extends StatelessWidget {
  final Task task;
  final VoidCallback? onTap;

  const TaskTile({super.key, required this.task, this.onTap});

  Color priorityColor() {
    switch (task.priority) {
      case Priority.low:
        return Colors.green;
      case Priority.medium:
        return Colors.orange;
      case Priority.high:
        return Colors.red;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isDone = task.status == TaskStatus.done;
    final String dueDate = DateFormat('dd/MM/yyyy').format(task.dueDate);

    return ListTile(
      leading: CircleAvatar(
        radius: 8,
        backgroundColor: priorityColor(),
      ),
      title: Text(
        task.title,
        style: TextStyle(
          decoration: isDone ? TextDecoration.lineThrough : null,
          color: isDone ? Colors.grey : null,
        ),
      ),
      subtitle: Text(
        'Échéance $dueDate',
        style: TextStyle(color: task.isOverdue ? Colors.red : null),
      ),
      onTap: onTap,
    );
  }
}

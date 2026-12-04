import 'package:flutter/material.dart';

import '../models/task.dart';

/// Pastille de couleur selon la priorité ; elle « vole » de la liste au détail.
class PriorityDot extends StatelessWidget {
  final Task task;
  final double radius;

  const PriorityDot({super.key, required this.task, this.radius = 8});

  static Color colorOf(Priority priority) {
    switch (priority) {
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
    return Hero(
      tag: 'priority-${task.id}',
      child: CircleAvatar(
        radius: radius,
        backgroundColor: colorOf(task.priority),
      ),
    );
  }
}

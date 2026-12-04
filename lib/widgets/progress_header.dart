import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/task_provider.dart';

class ProgressHeader extends StatelessWidget {
  const ProgressHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final TaskProvider provider = context.watch<TaskProvider>();
    final int total = provider.allTasks.length;
    final int done = provider.doneCount;
    final int percent = (provider.progress * 100).round();
    final int overdue = provider.overdueCount;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$done / $total tâches terminées ($percent %)'),
          // Affiché seulement s'il y a des tâches en retard
          if (overdue > 0)
            Text(
              overdue == 1 ? '1 tâche en retard' : '$overdue tâches en retard',
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          const SizedBox(height: 8),
          // La barre glisse vers la nouvelle valeur au lieu de sauter
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: provider.progress),
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeOut,
            builder: (context, value, child) => LinearProgressIndicator(
              value: value,
              minHeight: 8,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ],
      ),
    );
  }
}

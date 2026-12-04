enum Priority {
  low('Basse'),
  medium('Moyenne'),
  high('Haute');

  const Priority(this.label);
  final String label;
}

enum TaskStatus {
  todo('À faire'),
  inProgress('En cours'),
  done('Terminé');

  const TaskStatus(this.label);
  final String label;

  /// Statut suivant : À faire -> En cours -> Terminé -> À faire.
  TaskStatus get next => values[(index + 1) % values.length];
}

class Task {
  final String id;
  final String title;
  final String description;
  final Priority priority;
  final TaskStatus status;
  final DateTime dueDate;

  const Task({
    required this.id,
    required this.title,
    this.description = '',
    required this.priority,
    this.status = TaskStatus.todo,
    required this.dueDate,
  });

  /// Vrai si l'échéance est avant aujourd'hui et que la tâche n'est pas terminée.
  bool get isOverdue {
    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);
    return dueDate.isBefore(today) && status != TaskStatus.done;
  }

  Task copyWith({
    String? title,
    String? description,
    Priority? priority,
    TaskStatus? status,
    DateTime? dueDate,
  }) {
    return Task(
      id: id, // l'id ne change jamais
      title: title ?? this.title,
      description: description ?? this.description,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      dueDate: dueDate ?? this.dueDate,
    );
  }
}

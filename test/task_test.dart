import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/models/task.dart';

void main() {
  test('next fait tourner les statuts', () {
    expect(TaskStatus.todo.next, TaskStatus.inProgress);
    expect(TaskStatus.inProgress.next, TaskStatus.done);
    expect(TaskStatus.done.next, TaskStatus.todo);
  });

  test('toJson puis fromJson redonne la même tâche', () {
    final Task task = Task(
      id: '42',
      title: 'Rendre le TP',
      description: 'Avec le fichier PROJET.md',
      priority: Priority.high,
      status: TaskStatus.inProgress,
      dueDate: DateTime(2026, 12, 12),
    );

    final Task copy = Task.fromJson(task.toJson());

    expect(copy.id, task.id);
    expect(copy.title, task.title);
    expect(copy.description, task.description);
    expect(copy.priority, task.priority);
    expect(copy.status, task.status);
    expect(copy.dueDate, task.dueDate);
  });

  test('fromJson accepte une description absente', () {
    final Task task = Task.fromJson({
      'id': '1',
      'title': 'Sans description',
      'priority': 'low',
      'status': 'todo',
      'dueDate': '2026-12-12T00:00:00.000',
    });

    expect(task.description, '');
  });

  group('isOverdue', () {
    final DateTime yesterday = DateTime.now().subtract(const Duration(days: 1));
    final DateTime tomorrow = DateTime.now().add(const Duration(days: 1));

    test('vrai si l\'échéance est passée et la tâche non terminée', () {
      final Task task = Task(
        id: '1',
        title: 'En retard',
        priority: Priority.low,
        dueDate: yesterday,
      );
      expect(task.isOverdue, isTrue);
    });

    test('faux si la tâche est terminée', () {
      final Task task = Task(
        id: '1',
        title: 'Finie',
        priority: Priority.low,
        status: TaskStatus.done,
        dueDate: yesterday,
      );
      expect(task.isOverdue, isFalse);
    });

    test('faux si l\'échéance est à venir', () {
      final Task task = Task(
        id: '1',
        title: 'À venir',
        priority: Priority.low,
        dueDate: tomorrow,
      );
      expect(task.isOverdue, isFalse);
    });

    test('faux si l\'échéance est aujourd\'hui', () {
      final Task task = Task(
        id: '1',
        title: 'Aujourd\'hui',
        priority: Priority.low,
        dueDate: DateTime.now(),
      );
      expect(task.isOverdue, isFalse);
    });
  });

  test('copyWith garde l\'id et ne change que les champs fournis', () {
    final Task task = Task(
      id: '7',
      title: 'Avant',
      priority: Priority.medium,
      dueDate: DateTime(2026, 12, 12),
    );

    final Task modified = task.copyWith(title: 'Après');

    expect(modified.id, '7');
    expect(modified.title, 'Après');
    expect(modified.priority, Priority.medium);
    expect(modified.status, TaskStatus.todo);
  });
}

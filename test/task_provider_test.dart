import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taskflow/models/task.dart';
import 'package:taskflow/providers/task_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late TaskProvider provider;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    provider = TaskProvider();
    provider.add(
      Task(
        id: '1',
        title: 'Préparer le rapport',
        priority: Priority.high,
        dueDate: DateTime(2026, 12, 12),
      ),
    );
    provider.add(
      Task(
        id: '2',
        title: 'Rapport final',
        priority: Priority.medium,
        status: TaskStatus.done,
        dueDate: DateTime(2026, 12, 15),
      ),
    );
    provider.add(
      Task(
        id: '3',
        title: 'Faire les courses',
        description: 'Penser au rapport de stage',
        priority: Priority.low,
        dueDate: DateTime(2026, 12, 20),
      ),
    );
  });

  test('setQuery ne tient pas compte des majuscules', () {
    provider.setQuery('RAPPORT');

    // titre OU description : les 3 tâches contiennent « rapport »
    expect(provider.tasks.length, 3);

    provider.setQuery('  final ');
    expect(provider.tasks.map((t) => t.id), ['2']);
  });

  test('la recherche se combine avec le filtre', () {
    provider.setQuery('rapport');
    provider.setFilter(TaskStatus.todo);

    expect(provider.tasks.map((t) => t.id), ['1', '3']);

    provider.setFilter(TaskStatus.done);
    expect(provider.tasks.map((t) => t.id), ['2']);
  });

  test('changeStatus et progression', () {
    expect(provider.doneCount, 1);

    provider.changeStatus(provider.findById('1')!); // À faire -> En cours
    provider.changeStatus(provider.findById('1')!); // En cours -> Terminé

    expect(provider.findById('1')!.status, TaskStatus.done);
    expect(provider.doneCount, 2);
    expect(provider.progress, closeTo(2 / 3, 0.001));
  });

  test('setSort trie par priorité puis par échéance', () {
    provider.add(
      Task(
        id: '4',
        title: 'Urgent',
        priority: Priority.high,
        dueDate: DateTime(2026, 12, 1),
      ),
    );

    provider.setSort(TaskSort.priority);
    expect(provider.tasks.first.priority, Priority.high);
    expect(provider.tasks.last.priority, Priority.low);

    provider.setSort(TaskSort.dueDate);
    expect(provider.tasks.map((t) => t.id), ['4', '1', '2', '3']);
  });

  test('remove supprime la tâche', () {
    provider.remove('3');

    expect(provider.findById('3'), isNull);
    expect(provider.allTasks.length, 2);
  });

  test('restore remet la tâche supprimée à sa place', () {
    final Task task = provider.findById('2')!;
    final int index = provider.remove('2');

    provider.restore(task, index);

    expect(provider.allTasks.map((t) => t.id), ['1', '2', '3']);
  });

  test('overdueCount compte les tâches en retard non terminées', () {
    final int before = provider.overdueCount;
    provider.add(
      Task(
        id: '4',
        title: 'En retard',
        priority: Priority.low,
        dueDate: DateTime(2020, 1, 1),
      ),
    );
    provider.add(
      Task(
        id: '5',
        title: 'En retard mais terminée',
        priority: Priority.low,
        status: TaskStatus.done,
        dueDate: DateTime(2020, 1, 1),
      ),
    );

    expect(provider.overdueCount, before + 1);
  });
}

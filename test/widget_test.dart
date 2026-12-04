import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taskflow/main.dart';
import 'package:taskflow/models/task.dart';
import 'package:taskflow/providers/settings_provider.dart';
import 'package:taskflow/providers/task_provider.dart';

/// Construit l'application avec ses deux providers déjà chargés.
Future<TaskProvider> pumpApp(WidgetTester tester) async {
  final TaskProvider taskProvider = TaskProvider();
  final SettingsProvider settingsProvider = SettingsProvider();
  await tester.runAsync(() async {
    await taskProvider.init();
    await settingsProvider.init();
  });

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: taskProvider),
        ChangeNotifierProvider.value(value: settingsProvider),
      ],
      child: const TaskFlowApp(),
    ),
  );
  await tester.pumpAndSettle();
  return taskProvider;
}

Task newTask(String id, String title) {
  return Task(
    id: id,
    title: title,
    priority: Priority.medium,
    dueDate: DateTime.now(),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({}); // stockage vide à chaque test
  });

  testWidgets('la liste vide affiche « Aucune tâche pour le moment »', (
    tester,
  ) async {
    await pumpApp(tester);

    expect(find.text('Aucune tâche pour le moment'), findsOneWidget);
  });

  testWidgets('le formulaire refuse un titre vide', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.byType(FloatingActionButton)); // agir
    await tester.pumpAndSettle(); // attendre la fin des animations
    expect(find.text('Nouvelle tâche'), findsOneWidget);

    await tester.tap(find.text('Enregistrer'));
    await tester.pump();

    expect(find.text('Le titre est obligatoire'), findsOneWidget); // vérifier
  });

  testWidgets('ajouter une tâche par le formulaire la fait apparaître', (
    tester,
  ) async {
    await pumpApp(tester);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Acheter du pain');
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();

    expect(find.text('Acheter du pain'), findsOneWidget);
    expect(find.text('Aucune tâche pour le moment'), findsNothing);
  });

  testWidgets('la recherche masque les tâches qui ne correspondent pas', (
    tester,
  ) async {
    final TaskProvider provider = await pumpApp(tester);
    provider.add(newTask('1', 'Rédiger le rapport'));
    provider.add(newTask('2', 'Faire les courses'));
    await tester.pumpAndSettle();

    final Finder searchField = find.descendant(
      of: find.byType(SearchBar),
      matching: find.byType(TextField),
    );
    await tester.enterText(searchField, 'RAPPORT');
    await tester.pumpAndSettle();

    expect(find.text('Rédiger le rapport'), findsOneWidget);
    expect(find.text('Faire les courses'), findsNothing);

    await tester.enterText(searchField, 'xyz');
    await tester.pumpAndSettle();
    expect(
      find.text('Aucune tâche ne correspond à votre recherche'),
      findsOneWidget,
    );
  });

  testWidgets('« Annuler » dans le SnackBar remet la tâche supprimée', (
    tester,
  ) async {
    final TaskProvider provider = await pumpApp(tester);
    provider.add(newTask('1', 'Tâche à supprimer'));
    await tester.pumpAndSettle();

    // balayage vers la gauche pour supprimer
    await tester.drag(find.text('Tâche à supprimer'), const Offset(-500, 0));
    await tester.pumpAndSettle();
    expect(find.text('Tâche à supprimer'), findsNothing);

    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();
    expect(find.text('Tâche à supprimer'), findsOneWidget);
  });

  testWidgets('petit écran : liste ; grand écran : grille', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(400, 800);
    addTearDown(tester.view.reset);

    final TaskProvider provider = await pumpApp(tester);
    provider.add(newTask('1', 'Une tâche'));
    await tester.pumpAndSettle();

    expect(find.byType(ListView), findsOneWidget);
    expect(find.byType(GridView), findsNothing);

    tester.view.physicalSize = const Size(1000, 800);
    await tester.pumpAndSettle();

    expect(find.byType(GridView), findsOneWidget);
  });
}

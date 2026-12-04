import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app_routes.dart';
import '../models/task.dart';
import '../providers/task_provider.dart';
import '../widgets/progress_header.dart';
import '../widgets/task_search_bar.dart';
import '../widgets/task_tile.dart';

class TaskListScreen extends StatelessWidget {
  const TaskListScreen({super.key});

  /// Ouvre le formulaire en création (la modification passe par le détail).
  Future<void> _addTask(BuildContext context) async {
    final Task? task = await Navigator.pushNamed<Task>(context, AppRoutes.form);
    if (task == null || !context.mounted) return;
    context.read<TaskProvider>().add(task);
  }

  void _deleteTask(BuildContext context, Task task) {
    final TaskProvider provider = context.read<TaskProvider>();
    final int index = provider.remove(task.id);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Tâche supprimée'),
        action: SnackBarAction(
          label: 'Annuler',
          onPressed: () => provider.restore(task, index),
        ),
      ),
    );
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
      final bool hasTasks = context.read<TaskProvider>().allTasks.isNotEmpty;
      return Center(
        child: Text(
          hasTasks
              ? 'Aucune tâche ne correspond à votre recherche'
              : 'Aucune tâche pour le moment',
        ),
      );
    }
    // Petit écran : liste ; grand écran (≥ 600 px) : grille de cartes
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 600) {
          return ListView.builder(
            itemCount: tasks.length,
            itemBuilder: (context, index) => _buildItem(context, tasks[index]),
          );
        }
        return GridView.builder(
          padding: const EdgeInsets.all(8),
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 360,
            mainAxisExtent: 96,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
          ),
          itemCount: tasks.length,
          itemBuilder: (context, index) =>
              _buildItem(context, tasks[index], asCard: true),
        );
      },
    );
  }

  /// Une tâche, utilisée par la liste ET par la grille (balayage = suppression).
  Widget _buildItem(BuildContext context, Task task, {bool asCard = false}) {
    final Widget tile = TaskTile(
      task: task,
      onTap: () =>
          Navigator.pushNamed(context, AppRoutes.detail, arguments: task.id),
    );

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
      child: asCard
          ? Card(
              margin: EdgeInsets.zero,
              clipBehavior: Clip.antiAlias,
              child: Center(child: tile),
            )
          : tile,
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
        actions: [
          PopupMenuButton<TaskSort>(
            icon: const Icon(Icons.sort),
            tooltip: 'Trier',
            initialValue: provider.sort,
            onSelected: (sort) => context.read<TaskProvider>().setSort(sort),
            itemBuilder: (context) => [
              for (final TaskSort sort in TaskSort.values)
                PopupMenuItem(value: sort, child: Text(sort.label)),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: 'Paramètres',
            onPressed: () => Navigator.pushNamed(context, AppRoutes.settings),
          ),
        ],
      ),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                const ProgressHeader(),
                const TaskSearchBar(),
                _buildFilters(context),
                Expanded(child: _buildList(context, tasks)),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addTask(context),
        tooltip: 'Nouvelle tâche',
        child: const Icon(Icons.add),
      ),
    );
  }
}

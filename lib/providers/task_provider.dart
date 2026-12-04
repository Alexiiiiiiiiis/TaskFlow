import 'package:flutter/foundation.dart';

import '../models/task.dart';
import '../services/storage_service.dart';

/// Ordre d'affichage des tâches (menu de tri de l'AppBar).
enum TaskSort {
  creation('Ordre de création'),
  dueDate('Échéance'),
  priority('Priorité');

  const TaskSort(this.label);
  final String label;
}

class TaskProvider extends ChangeNotifier {
  final StorageService _storage = StorageService();
  final List<Task> _tasks = [];
  TaskStatus? _filter; // null = toutes les tâches
  String _query = ''; // texte recherché, en minuscules
  TaskSort _sort = TaskSort.creation;
  bool _isLoading = false;

  TaskStatus? get filter => _filter;
  String get query => _query;
  TaskSort get sort => _sort;
  bool get isLoading => _isLoading;
  List<Task> get allTasks => List.unmodifiable(_tasks);

  /// Tâches affichées : elles respectent le filtre de statut ET la recherche,
  /// dans l'ordre de tri choisi.
  List<Task> get tasks {
    final List<Task> result = _tasks.where(_matches).toList();
    switch (_sort) {
      case TaskSort.creation:
        break;
      case TaskSort.dueDate:
        result.sort((a, b) => a.dueDate.compareTo(b.dueDate));
      case TaskSort.priority:
        // Haute d'abord : on compare les index à l'envers
        result.sort((a, b) => b.priority.index.compareTo(a.priority.index));
    }
    return result;
  }

  bool _matches(Task t) {
    final bool okStatus = _filter == null || t.status == _filter;
    final bool okQuery =
        _query.isEmpty ||
        t.title.toLowerCase().contains(_query) ||
        t.description.toLowerCase().contains(_query);
    return okStatus && okQuery;
  }

  /// La tâche qui a cet id, ou null si elle n'existe plus.
  Task? findById(String id) {
    for (final Task task in _tasks) {
      if (task.id == id) return task;
    }
    return null;
  }

  /// Nombre de tâches terminées.
  int get doneCount => _tasks.where((t) => t.status == TaskStatus.done).length;

  /// Nombre de tâches en retard (échéance passée et pas terminées).
  int get overdueCount => _tasks.where((t) => t.isOverdue).length;

  /// Avancement entre 0.0 et 1.0 (0 si la liste est vide).
  double get progress => _tasks.isEmpty ? 0 : doneCount / _tasks.length;

  /// Charge les tâches enregistrées au démarrage de l'application.
  Future<void> init() async {
    _isLoading = true;
    notifyListeners();

    final List<Task> saved = await _storage.load();
    _tasks
      ..clear()
      ..addAll(saved);

    _isLoading = false;
    notifyListeners();
  }

  /// Sauvegarde automatique après chaque modification.
  Future<void> _save() => _storage.save(_tasks);

  void add(Task task) {
    _tasks.add(task);
    _save();
    notifyListeners();
  }

  /// Remplace la tâche qui a le même id.
  void update(Task task) {
    final int index = _tasks.indexWhere((t) => t.id == task.id);
    if (index == -1) return;
    _tasks[index] = task;
    _save();
    notifyListeners();
  }

  /// Supprime la tâche et renvoie sa position (utile pour « Annuler »).
  int remove(String id) {
    final int index = _tasks.indexWhere((t) => t.id == id);
    if (index == -1) return -1;
    _tasks.removeAt(index);
    _save();
    notifyListeners();
    return index;
  }

  /// Remet une tâche supprimée à sa place (bouton « Annuler » du SnackBar).
  void restore(Task task, int index) {
    if (index < 0 || index > _tasks.length) {
      _tasks.add(task);
    } else {
      _tasks.insert(index, task);
    }
    _save();
    notifyListeners();
  }

  /// Passe la tâche au statut suivant (la sauvegarde se fait dans update).
  void changeStatus(Task task) {
    update(task.copyWith(status: task.status.next));
  }

  void setFilter(TaskStatus? status) {
    _filter = status;
    notifyListeners();
  }

  void setSort(TaskSort sort) {
    _sort = sort;
    notifyListeners();
  }

  /// Enregistre la recherche en minuscules et sans espaces autour.
  void setQuery(String value) {
    _query = value.trim().toLowerCase();
    notifyListeners();
  }
}

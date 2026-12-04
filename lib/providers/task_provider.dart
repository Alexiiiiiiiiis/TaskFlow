import 'package:flutter/foundation.dart';

import '../models/task.dart';
import '../services/storage_service.dart';

class TaskProvider extends ChangeNotifier {
  final StorageService _storage = StorageService();
  final List<Task> _tasks = [];
  TaskStatus? _filter; // null = toutes les tâches
  String _query = ''; // texte recherché, en minuscules
  bool _isLoading = false;

  TaskStatus? get filter => _filter;
  String get query => _query;
  bool get isLoading => _isLoading;
  List<Task> get allTasks => List.unmodifiable(_tasks);

  /// Tâches affichées : elles respectent le filtre de statut ET la recherche.
  List<Task> get tasks => _tasks.where(_matches).toList();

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

  void remove(String id) {
    _tasks.removeWhere((t) => t.id == id);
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

  /// Enregistre la recherche en minuscules et sans espaces autour.
  void setQuery(String value) {
    _query = value.trim().toLowerCase();
    notifyListeners();
  }
}

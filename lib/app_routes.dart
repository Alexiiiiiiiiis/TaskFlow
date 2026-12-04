import 'package:flutter/material.dart';

import 'models/task.dart';
import 'screens/settings_screen.dart';
import 'screens/task_detail_screen.dart';
import 'screens/task_form_screen.dart';
import 'screens/task_list_screen.dart';

class AppRoutes {
  static const String home = '/';
  static const String detail = '/task';
  static const String form = '/form';
  static const String settings = '/settings';

  static Route<dynamic>? onGenerateRoute(RouteSettings routeSettings) {
    switch (routeSettings.name) {
      case home:
        return MaterialPageRoute(builder: (_) => const TaskListScreen());
      case detail:
        final String taskId = routeSettings.arguments as String;
        return MaterialPageRoute(
          builder: (_) => TaskDetailScreen(taskId: taskId),
        );
      case form:
        final Task? task = routeSettings.arguments as Task?; // null = création
        // <Task> est important : cet écran RENVOIE une Task avec pop
        return MaterialPageRoute<Task>(
          builder: (_) => TaskFormScreen(task: task),
        );
      case settings:
        return MaterialPageRoute(builder: (_) => const SettingsScreen());
    }
    return null; // route inconnue
  }

  // Raccourcis de navigation, comme le NavigatorHelper du cours.

  static void toDetail({required BuildContext context, required Task task}) {
    Navigator.pushNamed(context, detail, arguments: task.id);
  }

  static void toSettings({required BuildContext context}) {
    Navigator.pushNamed(context, settings);
  }

  static Future<Task?> toForm({required BuildContext context, Task? task}) {
    return Navigator.pushNamed<Task>(context, form, arguments: task);
  }
}

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/task.dart';

class TaskFormScreen extends StatefulWidget {
  final Task? task; // null = création, sinon modification

  const TaskFormScreen({super.key, this.task});

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descriptionCtrl = TextEditingController();
  Priority _priority = Priority.medium;
  DateTime _dueDate = DateTime.now();

  bool get isEdit => widget.task != null;

  @override
  void initState() {
    super.initState();
    final Task? task = widget.task;
    if (task != null) {
      // Modification : on pré-remplit les champs
      _titleCtrl.text = task.title;
      _descriptionCtrl.text = task.description;
      _priority = task.priority;
      _dueDate = task.dueDate;
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descriptionCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() => _dueDate = picked);
    }
  }

  void _submit() {
    // champ invalide : on s'arrête
    if (!_formKey.currentState!.validate()) return;

    final String title = _titleCtrl.text.trim();
    final String description = _descriptionCtrl.text.trim();
    final Task? oldTask = widget.task;

    final Task task = oldTask == null
        ? Task(
            id: DateTime.now().microsecondsSinceEpoch.toString(),
            title: title,
            description: description,
            priority: _priority,
            dueDate: _dueDate,
          )
        : oldTask.copyWith(
            title: title,
            description: description,
            priority: _priority,
            dueDate: _dueDate,
          );

    Navigator.pop(context, task);
  }

  @override
  Widget build(BuildContext context) {
    final String dueDate = DateFormat('dd/MM/yyyy').format(_dueDate);

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Modifier la tâche' : 'Nouvelle tâche'),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      // Sur grand écran, le formulaire ne dépasse pas 600 px de large
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                TextFormField(
                  controller: _titleCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Titre',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) {
                    final String value = v?.trim() ?? '';
                    if (value.isEmpty) return 'Le titre est obligatoire';
                    if (value.length < 3) return '3 caractères minimum';
                    return null; // null = valide
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _descriptionCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Description (facultative)',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<Priority>(
                  initialValue: _priority,
                  decoration: const InputDecoration(
                    labelText: 'Priorité',
                    border: OutlineInputBorder(),
                  ),
                  items: Priority.values
                      .map(
                        (p) => DropdownMenuItem(value: p, child: Text(p.label)),
                      )
                      .toList(),
                  onChanged: (p) {
                    if (p != null) setState(() => _priority = p);
                  },
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(child: Text('Échéance : $dueDate')),
                    TextButton.icon(
                      onPressed: _pickDate,
                      icon: const Icon(Icons.calendar_today),
                      label: const Text('Choisir'),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _submit,
                  child: const Text('Enregistrer'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

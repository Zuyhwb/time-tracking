import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/models/project_model.dart';
import '../../core/models/task_model.dart';
import '../../core/state/time_entry_state.dart';

class ProjectManagementScreen extends StatelessWidget {
  const ProjectManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TimeEntryProvider>();

    return _ManageItemsScaffold(
      title: 'Manage Projects',
      dialogTitle: 'Add Project',
      fieldLabel: 'Project Name',
      items: provider.projects
          .map((p) => _NamedItem(id: p.id, name: p.name))
          .toList(),
      onDelete: provider.deleteProject,
      onAdd: (name) => provider.addProject(
        Project(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          name: name,
        ),
      ),
    );
  }
}

class TaskManagementScreen extends StatelessWidget {
  const TaskManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TimeEntryProvider>();

    return _ManageItemsScaffold(
      title: 'Manage Tasks',
      dialogTitle: 'Add Task',
      fieldLabel: 'Task Name',
      items: provider.tasks
          .map((t) => _NamedItem(id: t.id, name: t.name))
          .toList(),
      onDelete: provider.deleteTask,
      onAdd: (name) => provider.addTask(
        Task(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          name: name,
        ),
      ),
    );
  }
}

class _NamedItem {
  final String id;
  final String name;

  _NamedItem({required this.id, required this.name});
}

class _ManageItemsScaffold extends StatelessWidget {
  final String title;
  final String dialogTitle;
  final String fieldLabel;
  final List<_NamedItem> items;
  final Future<void> Function(String id) onDelete;
  final Future<void> Function(String name) onAdd;

  const _ManageItemsScaffold({
    required this.title,
    required this.dialogTitle,
    required this.fieldLabel,
    required this.items,
    required this.onDelete,
    required this.onAdd,
  });

  static const Color _purpleColor = Color(0xFF3E1C59);
  static const Color _yellowColor = Color(0xFFF3C33C);

  Future<void> _showAddDialog(BuildContext context) async {
    final controller = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(dialogTitle),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(
            labelText: fieldLabel,
            labelStyle: const TextStyle(color: Colors.blue),
            focusedBorder: const UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.blue, width: 2),
            ),
            enabledBorder: const UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.blue),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel', style: TextStyle(color: Colors.blue)),
          ),
          TextButton(
            onPressed: () async {
              final text = controller.text.trim();
              if (text.isNotEmpty) {
                await onAdd(text);
              }
              if (dialogContext.mounted) Navigator.pop(dialogContext);
            },
            child: const Text('Add', style: TextStyle(color: Colors.blue)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: _purpleColor,
        foregroundColor: Colors.white,
        centerTitle: true,
        title: Text(title),
      ),
      body: ListView.builder(
        itemCount: items.length,
        itemBuilder: (context, index) {
          final item = items[index];
          return ListTile(
            title: Text(item.name),
            trailing: IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () => onDelete(item.id),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: _yellowColor,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        onPressed: () => _showAddDialog(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}

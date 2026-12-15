import 'dart:convert';

import 'package:localstorage/localstorage.dart';

import '../../core/models/project_model.dart';
import '../../core/models/task_model.dart';
import '../../core/models/time_entry_model.dart';
import 'base_storage_service.dart';

class LocalStorageService implements StorageService {
  static const _projectsKey = 'projects';
  static const _tasksKey = 'tasks';
  static const _timeEntriesKey = 'timeEntries';

  @override
  Future<void> init() async {
    await initLocalStorage();

    if (localStorage.getItem(_projectsKey) == null) {
      final defaultProjects = [
        Project(id: '1', name: 'Project Alpha'),
        Project(id: '2', name: 'Project Beta'),
        Project(id: '3', name: 'Project Gamma'),
      ];
      _saveList(_projectsKey, defaultProjects.map((e) => e.toJson()).toList());
    }

    if (localStorage.getItem(_tasksKey) == null) {
      final defaultTasks = [
        Task(id: '1', name: 'Task A'),
        Task(id: '2', name: 'Task B'),
        Task(id: '3', name: 'Task C'),
      ];
      _saveList(_tasksKey, defaultTasks.map((e) => e.toJson()).toList());
    }

    if (localStorage.getItem(_timeEntriesKey) == null) {
      _saveList(_timeEntriesKey, []);
    }
  }

  List<Map<String, dynamic>> _readList(String key) {
    final raw = localStorage.getItem(key);
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded.cast<Map<String, dynamic>>();
  }

  void _saveList(String key, List<Map<String, dynamic>> items) {
    localStorage.setItem(key, jsonEncode(items));
  }

  @override
  Future<List<Project>> getProjects() async {
    return _readList(_projectsKey).map(Project.fromMap).toList();
  }

  @override
  Future<void> insertProject(Project project) async {
    final list = await getProjects();
    final idx = list.indexWhere((e) => e.id == project.id);
    if (idx >= 0) {
      list[idx] = project;
    } else {
      list.add(project);
    }
    _saveList(_projectsKey, list.map((e) => e.toJson()).toList());
  }

  @override
  Future<void> deleteProject(String id) async {
    final list = await getProjects();
    list.removeWhere((e) => e.id == id);
    _saveList(_projectsKey, list.map((e) => e.toJson()).toList());
  }

  @override
  Future<List<Task>> getTasks() async {
    return _readList(_tasksKey).map(Task.fromMap).toList();
  }

  @override
  Future<void> insertTask(Task task) async {
    final list = await getTasks();
    final idx = list.indexWhere((e) => e.id == task.id);
    if (idx >= 0) {
      list[idx] = task;
    } else {
      list.add(task);
    }
    _saveList(_tasksKey, list.map((e) => e.toJson()).toList());
  }

  @override
  Future<void> deleteTask(String id) async {
    final list = await getTasks();
    list.removeWhere((e) => e.id == id);
    _saveList(_tasksKey, list.map((e) => e.toJson()).toList());
  }

  @override
  Future<List<TimeEntry>> getTimeEntries() async {
    final entries = _readList(_timeEntriesKey).map(TimeEntry.fromMap).toList();
    entries.sort((a, b) => b.date.compareTo(a.date));
    return entries;
  }

  @override
  Future<void> insertTimeEntry(TimeEntry entry) async {
    final list = await getTimeEntries();
    final idx = list.indexWhere((e) => e.id == entry.id);
    if (idx >= 0) {
      list[idx] = entry;
    } else {
      list.add(entry);
    }
    _saveList(_timeEntriesKey, list.map((e) => e.toJson()).toList());
  }

  @override
  Future<void> deleteTimeEntry(String id) async {
    final list = await getTimeEntries();
    list.removeWhere((e) => e.id == id);
    _saveList(_timeEntriesKey, list.map((e) => e.toJson()).toList());
  }
}


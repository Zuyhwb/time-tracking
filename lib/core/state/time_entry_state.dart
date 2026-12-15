import 'package:collection/collection.dart';
import 'package:flutter/material.dart';

import '../models/project_model.dart';
import '../models/task_model.dart';
import '../models/time_entry_model.dart';
import '../../data/storage/base_storage_service.dart';

class TimeEntryProvider with ChangeNotifier {
  final StorageService _storage;

  List<TimeEntry> _entries = [];
  List<Project> _projects = [];
  List<Task> _tasks = [];
  bool _isLoading = false;

  TimeEntryProvider(this._storage);

  List<TimeEntry> get entries => List.unmodifiable(_entries);
  List<Project> get projects => List.unmodifiable(_projects);
  List<Task> get tasks => List.unmodifiable(_tasks);
  bool get isLoading => _isLoading;

  Map<String, List<TimeEntry>> get entriesGroupedByProject {
    return groupBy(_entries, (TimeEntry entry) => entry.projectId);
  }

  Future<void> loadData() async {
    _isLoading = true;
    notifyListeners();

    await _storage.init();
    _projects = await _storage.getProjects();
    _tasks = await _storage.getTasks();
    _entries = await _storage.getTimeEntries();

    _isLoading = false;
    notifyListeners();
  }

  Future<void> addTimeEntry(TimeEntry entry) async {
    await _storage.insertTimeEntry(entry);
    _entries = await _storage.getTimeEntries();
    notifyListeners();
  }

  Future<void> deleteTimeEntry(String id) async {
    await _storage.deleteTimeEntry(id);
    _entries.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  Future<void> addProject(Project project) async {
    await _storage.insertProject(project);
    _projects = await _storage.getProjects();
    notifyListeners();
  }

  Future<void> deleteProject(String id) async {
    await _storage.deleteProject(id);
    _projects.removeWhere((p) => p.id == id);
    notifyListeners();
  }

  Future<void> addTask(Task task) async {
    await _storage.insertTask(task);
    _tasks = await _storage.getTasks();
    notifyListeners();
  }

  Future<void> deleteTask(String id) async {
    await _storage.deleteTask(id);
    _tasks.removeWhere((t) => t.id == id);
    notifyListeners();
  }

  Project? getProjectById(String id) {
    return _projects.firstWhereOrNull((p) => p.id == id);
  }

  Task? getTaskById(String id) {
    return _tasks.firstWhereOrNull((t) => t.id == id);
  }
}


import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../../core/models/project_model.dart';
import '../../core/models/task_model.dart';
import '../../core/models/time_entry_model.dart';
import 'base_storage_service.dart';

class SqfliteStorageService implements StorageService {
  Database? _db;

  Future<Database> get _database async {
    if (_db != null) return _db!;
    await init();
    return _db!;
  }

  @override
  Future<void> init() async {
    if (_db != null) return;
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'time_tracker.db');

    _db = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE projects (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            isDefault INTEGER NOT NULL DEFAULT 0
          )
        ''');

        await db.execute('''
          CREATE TABLE tasks (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE time_entries (
            id TEXT PRIMARY KEY,
            projectId TEXT NOT NULL,
            taskId TEXT NOT NULL,
            totalTime REAL NOT NULL,
            date TEXT NOT NULL,
            notes TEXT NOT NULL
          )
        ''');

        await _seedDefaults(db);
      },
    );
  }

  Future<void> _seedDefaults(Database db) async {
    final defaultProjects = [
      Project(id: '1', name: 'Project Alpha'),
      Project(id: '2', name: 'Project Beta'),
      Project(id: '3', name: 'Project Gamma'),
    ];
    for (final project in defaultProjects) {
      await db.insert('projects', project.toMap());
    }

    final defaultTasks = [
      Task(id: '1', name: 'Task A'),
      Task(id: '2', name: 'Task B'),
      Task(id: '3', name: 'Task C'),
    ];
    for (final task in defaultTasks) {
      await db.insert('tasks', task.toMap());
    }
  }

  @override
  Future<List<Project>> getProjects() async {
    final db = await _database;
    final rows = await db.query('projects');
    return rows.map(Project.fromMap).toList();
  }

  @override
  Future<void> insertProject(Project project) async {
    final db = await _database;
    await db.insert(
      'projects',
      project.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> deleteProject(String id) async {
    final db = await _database;
    await db.delete('projects', where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<List<Task>> getTasks() async {
    final db = await _database;
    final rows = await db.query('tasks');
    return rows.map(Task.fromMap).toList();
  }

  @override
  Future<void> insertTask(Task task) async {
    final db = await _database;
    await db.insert(
      'tasks',
      task.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> deleteTask(String id) async {
    final db = await _database;
    await db.delete('tasks', where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<List<TimeEntry>> getTimeEntries() async {
    final db = await _database;
    final rows = await db.query('time_entries', orderBy: 'date DESC');
    return rows.map(TimeEntry.fromMap).toList();
  }

  @override
  Future<void> insertTimeEntry(TimeEntry entry) async {
    final db = await _database;
    await db.insert(
      'time_entries',
      entry.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> deleteTimeEntry(String id) async {
    final db = await _database;
    await db.delete('time_entries', where: 'id = ?', whereArgs: [id]);
  }
}


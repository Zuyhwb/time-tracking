import '../../core/models/project_model.dart';
import '../../core/models/task_model.dart';
import '../../core/models/time_entry_model.dart';

abstract class StorageService {
  Future<void> init();

  Future<List<Project>> getProjects();
  Future<void> insertProject(Project project);
  Future<void> deleteProject(String id);

  Future<List<Task>> getTasks();
  Future<void> insertTask(Task task);
  Future<void> deleteTask(String id);

  Future<List<TimeEntry>> getTimeEntries();
  Future<void> insertTimeEntry(TimeEntry entry);
  Future<void> deleteTimeEntry(String id);
}


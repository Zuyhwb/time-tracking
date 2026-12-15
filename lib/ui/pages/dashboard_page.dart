import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/models/time_entry_model.dart';
import '../../core/state/time_entry_state.dart';
import 'entry_form_page.dart';
import 'manage_projects_tasks_page.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const Color _tealColor = Color(0xFF3E897E);
  static const Color _yellowColor = Color(0xFFF3C33C);

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: _tealColor,
          elevation: 0,
          centerTitle: true,
          iconTheme: const IconThemeData(color: Colors.black87),
          title: const Text(
            'Time Tracking',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w500,
            ),
          ),
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Color(0xFF1F3B36),
            labelStyle: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
            unselectedLabelStyle: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
            indicatorColor: _yellowColor,
            indicatorWeight: 3,
            dividerColor: Colors.transparent,
            tabs: [
              Tab(text: 'All Entries'),
              Tab(text: 'Grouped by Projects'),
            ],
          ),
        ),
        drawer: Drawer(
          backgroundColor: Colors.white,
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              const DrawerHeader(
                decoration: BoxDecoration(color: _tealColor),
                child: Center(
                  child: Text(
                    'Menu',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.folder, color: Colors.black87),
                title: const Text('Projects'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ProjectManagementScreen(),
                    ),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.assignment, color: Colors.black87),
                title: const Text('Tasks'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const TaskManagementScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        body: Consumer<TimeEntryProvider>(
          builder: (context, provider, _) {
            if (provider.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            return TabBarView(
              children: [
                _AllEntriesTab(provider: provider),
                _GroupedByProjectsTab(provider: provider),
              ],
            );
          },
        ),
        floatingActionButton: FloatingActionButton(
          backgroundColor: _yellowColor,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const AddTimeEntryScreen(),
              ),
            );
          },
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.hourglass_empty,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'No time entries yet!',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Tap the + button to add your first entry.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AllEntriesTab extends StatelessWidget {
  final TimeEntryProvider provider;

  const _AllEntriesTab({required this.provider});

  @override
  Widget build(BuildContext context) {
    if (provider.entries.isEmpty) {
      return const _EmptyState();
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: provider.entries.length,
      itemBuilder: (context, index) {
        final entry = provider.entries[index];
        final project = provider.getProjectById(entry.projectId);
        final task = provider.getTaskById(entry.taskId);

        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: ListTile(
            title: Text(
              '${project?.name ?? 'Unknown Project'} - ${task?.name ?? 'Unknown Task'}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text('Total Time: ${entry.totalTime} hours'),
                Text('Date: ${DateFormat('MMM dd, yyyy').format(entry.date)}'),
                if (entry.notes.isNotEmpty) Text('Note: ${entry.notes}'),
              ],
            ),
            trailing: IconButton(
              icon: const Icon(Icons.delete, color: Colors.redAccent),
              onPressed: () => provider.deleteTimeEntry(entry.id),
            ),
          ),
        );
      },
    );
  }
}

class _GroupedByProjectsTab extends StatelessWidget {
  final TimeEntryProvider provider;

  const _GroupedByProjectsTab({required this.provider});

  @override
  Widget build(BuildContext context) {
    if (provider.entries.isEmpty) {
      return const _EmptyState();
    }

    final grouped = provider.entriesGroupedByProject;
    final projectIds = grouped.keys.toList();

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: projectIds.length,
      itemBuilder: (context, index) {
        final projectId = projectIds[index];
        final List<TimeEntry> projectEntries = grouped[projectId] ?? [];
        final project = provider.getProjectById(projectId);
        final totalHours = projectEntries.fold<double>(
          0,
          (sum, e) => sum + e.totalTime,
        );

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      project?.name ?? 'Unknown Project',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: HomeScreen._tealColor,
                      ),
                    ),
                    Text(
                      '${totalHours.toStringAsFixed(1)} hrs',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                const Divider(),
                ...projectEntries.map((entry) {
                  final task = provider.getTaskById(entry.taskId);
                  return ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(task?.name ?? 'Unknown Task'),
                    subtitle: Text(
                      '${entry.totalTime} hrs • ${DateFormat('MMM dd, yyyy').format(entry.date)}',
                    ),
                    trailing: IconButton(
                      icon: const Icon(
                        Icons.delete_outline,
                        color: Colors.redAccent,
                      ),
                      onPressed: () => provider.deleteTimeEntry(entry.id),
                    ),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }
}


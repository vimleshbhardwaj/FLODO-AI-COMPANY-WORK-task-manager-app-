import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/task_provider.dart';
import '../providers/search_provider.dart';
import '../widgets/task_card.dart';
import '../providers/filter_provider.dart';
import '../models/task.dart';
import '../utils/page_transitions.dart';
import 'task_form_screen.dart';
import '../widgets/search_bar_widget.dart';

class TaskListScreen extends ConsumerWidget {
  const TaskListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasksAsync = ref.watch(taskListProvider);
    final searchQuery = ref.watch(searchProvider);
    final filter = ref.watch(filterProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tasks'),
        actions: [
          PopupMenuButton<TaskFilter>(
            icon: const Icon(Icons.filter_list),
            initialValue: filter,
            tooltip: 'Filter Tasks',
            onSelected: (val) {
              ref.read(filterProvider.notifier).state = val;
            },
            itemBuilder: (context) {
              return TaskFilter.values.map((f) {
                return PopupMenuItem(
                  value: f,
                  child: Text(
                    f.label,
                    style: TextStyle(
                      fontWeight: f == filter ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                );
              }).toList();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          SearchBarWidget(),
          Expanded(
            child: tasksAsync.when(
              data: (tasks) {
                final filteredTasks = tasks.where((t) {
                  bool matchesSearch = true;
                  if (searchQuery.isNotEmpty) {
                    final q = searchQuery.toLowerCase();
                    matchesSearch = t.title.toLowerCase().contains(q) || 
                                    t.description.toLowerCase().contains(q);
                  }

                  bool matchesFilter = true;
                  if (filter == TaskFilter.todo) matchesFilter = t.status == TaskStatus.todo;
                  if (filter == TaskFilter.inProgress) matchesFilter = t.status == TaskStatus.inProgress;
                  if (filter == TaskFilter.done) matchesFilter = t.status == TaskStatus.done;

                  return matchesSearch && matchesFilter;
                }).toList();

                if (filteredTasks.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.assignment_turned_in_outlined, size: 80, color: Colors.grey.shade300),
                        const SizedBox(height: 16),
                        Text('No Tasks Found', style: TextStyle(fontSize: 20, color: Colors.grey.shade600, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Text('Modify filters or add a new task.', style: TextStyle(color: Colors.grey.shade500)),
                      ],
                    ),
                  );
                }

                return ReorderableListView.builder(
                  buildDefaultDragHandles: false,
                  itemCount: filteredTasks.length,
                  onReorder: (oldIndex, newIndex) {
                    if (searchQuery.isNotEmpty || filter != TaskFilter.all) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Reordering is temporarily disabled while searching or filtering.'), 
                          duration: Duration(seconds: 2),
                        ),
                      );
                      return;
                    }
                    ref.read(taskListProvider.notifier).reorderTasks(oldIndex, newIndex);
                  },
                  itemBuilder: (context, index) {
                    final task = filteredTasks[index];
                    return TaskCard(
                      key: ValueKey(task.id ?? 'new_task_${task.hashCode}'),
                      task: task,
                      index: index,
                    );
                  },
                );
              },
              loading: () => ListView.builder(
                itemCount: 5,
                itemBuilder: (context, index) => Card(
                  elevation: 0,
                  color: Colors.white,
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: ListTile(
                    leading: Container(width: 24, height: 24, decoration: BoxDecoration(color: Colors.grey.shade200, shape: BoxShape.circle)),
                    title: Container(width: double.infinity, height: 16, color: Colors.grey.shade200),
                    subtitle: Container(width: 100, height: 12, color: Colors.grey.shade200),
                    trailing: Container(width: 60, height: 24, decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(12))),
                  ),
                ),
              ),
              error: (err, stack) => Center(child: Text('Error: $err')),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            SlideFadePageRoute(page: const TaskFormScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

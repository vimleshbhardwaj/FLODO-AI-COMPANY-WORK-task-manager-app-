import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/task.dart';
import '../database/database_helper.dart';

final taskListProvider = StateNotifierProvider<TaskNotifier, AsyncValue<List<Task>>>((ref) {
  return TaskNotifier();
});

class TaskNotifier extends StateNotifier<AsyncValue<List<Task>>> {
  TaskNotifier() : super(const AsyncValue.loading()) {
    loadTasks();
  }

  Future<void> loadTasks() async {
    try {
      final tasks = await DatabaseHelper.instance.getTasks();
      state = AsyncValue.data(tasks);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> addTask(Task task) async {
    final currentTasks = state.valueOrNull ?? [];
    int newSortOrder = currentTasks.isEmpty ? 0 : currentTasks.last.sortOrder + 1;
    final newTask = task.copyWith(sortOrder: newSortOrder);

    await DatabaseHelper.instance.insertTask(newTask);
    await loadTasks();
  }

  Future<void> updateTask(Task task) async {
    await DatabaseHelper.instance.updateTask(task);
    await loadTasks();
  }

  Future<void> deleteTask(int id) async {
    await DatabaseHelper.instance.deleteTask(id);
    await loadTasks();
  }

  Future<void> reorderTasks(int oldIndex, int newIndex) async {
    final currentTasks = state.valueOrNull;
    if (currentTasks == null) return;

    final List<Task> updatedTasks = List.from(currentTasks);
    
    // adjust index for removing from current location
    if (newIndex > oldIndex) {
      newIndex -= 1;
    }
    
    final Task task = updatedTasks.removeAt(oldIndex);
    updatedTasks.insert(newIndex, task);

    // Optimistic UI update instantly
    state = AsyncValue.data(updatedTasks);
    
    // Persist new sort order in DB
    await DatabaseHelper.instance.reorderTasks(updatedTasks);
    
    // Ensure accurate state from DB
    await loadTasks();
  }
}

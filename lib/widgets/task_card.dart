import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import '../models/task.dart';
import '../providers/task_provider.dart';
import '../utils/page_transitions.dart';
import '../screens/task_form_screen.dart';
import '../providers/search_provider.dart';
import 'highlighted_text.dart';

class TaskCard extends ConsumerWidget {
  final Task task;
  final int index;

  const TaskCard({
    super.key, 
    required this.task,
    required this.index,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final searchQuery = ref.watch(searchProvider);
    final isBlocked = task.blockedById != null && task.blockedByStatus != TaskStatus.done;
    final dateStr = DateFormat.yMMMd().format(task.dueDate);
    final isOverdue = task.dueDate.isBefore(DateTime.now()) && task.status != TaskStatus.done;

    Color statusColor;
    Color statusBgColor;
    switch (task.status) {
      case TaskStatus.todo:
        statusColor = Colors.grey.shade700;
        statusBgColor = Colors.grey.shade200;
        break;
      case TaskStatus.inProgress:
        statusColor = Colors.amber.shade800;
        statusBgColor = Colors.amber.shade100;
        break;
      case TaskStatus.done:
        statusColor = Colors.green.shade700;
        statusBgColor = Colors.green.shade100;
        break;
    }

    Widget content = ListTile(
      leading: ReorderableDragStartListener(
        index: index,
        child: const Icon(Icons.drag_indicator, color: Colors.grey),
      ),
      title: HighlightedText(
        text: task.title,
        query: searchQuery,
        baseStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: isOverdue ? Colors.red.shade100 : Colors.grey.shade200,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'Due: $dateStr',
              style: TextStyle(
                fontSize: 12,
                color: isOverdue ? Colors.red.shade900 : Colors.grey.shade800,
                fontWeight: isOverdue ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
          if (isBlocked) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(Icons.lock, size: 14, color: Colors.blueGrey),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    'Blocked by: ${task.blockedByTitle ?? 'Unknown'}',
                    style: const TextStyle(color: Colors.blueGrey, fontSize: 12, fontWeight: FontWeight.bold),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: statusBgColor,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          task.status.label,
          style: TextStyle(
            color: statusColor,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      onTap: () {
        Navigator.push(
          context,
          SlideFadePageRoute(page: TaskFormScreen(existingTask: task)),
        );
      },
    );

    if (isBlocked) {
      content = Opacity(
        opacity: 0.5,
        child: content,
      );
    }

    return Slidable(
      key: ValueKey(task.id),
      endActionPane: ActionPane(
        motion: const ScrollMotion(),
        children: [
          SlidableAction(
            onPressed: (context) {
              final notifier = ref.read(taskListProvider.notifier);
              final removedTask = task;
              notifier.deleteTask(task.id!);
              
              ScaffoldMessenger.of(context).clearSnackBars();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('${task.title} deleted'),
                  action: SnackBarAction(
                    label: 'UNDO',
                    onPressed: () {
                      notifier.addTask(removedTask);
                    },
                  ),
                ),
              );
            },
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
            icon: Icons.delete,
            label: 'Delete',
            borderRadius: BorderRadius.circular(12),
          ),
        ],
      ),
      child: Card(
        elevation: 2,
        color: isBlocked ? Colors.grey.shade200 : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: content,
      ),
    );
  }
}

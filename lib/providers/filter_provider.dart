import 'package:flutter_riverpod/flutter_riverpod.dart';

enum TaskFilter {
  all('All'),
  todo('To-Do'),
  inProgress('In Progress'),
  done('Done');

  final String label;
  const TaskFilter(this.label);
}

final filterProvider = StateProvider<TaskFilter>((ref) => TaskFilter.all);

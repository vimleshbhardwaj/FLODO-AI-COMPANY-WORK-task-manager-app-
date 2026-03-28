enum TaskStatus {
  todo('To-Do'),
  inProgress('In Progress'),
  done('Done');

  final String label;
  const TaskStatus(this.label);

  factory TaskStatus.fromString(String status) {
    return TaskStatus.values.firstWhere(
      (e) => e.label == status,
      orElse: () => TaskStatus.todo,
    );
  }
}

class Task {
  final int? id;
  final String title;
  final String description;
  final DateTime dueDate;
  final TaskStatus status;
  final int? blockedById;
  final int sortOrder;

  // Extra field populated during database GET for UI display
  final String? blockedByTitle;
  // Extra field to check if the blocker is done
  final TaskStatus? blockedByStatus;

  Task({
    this.id,
    required this.title,
    required this.description,
    required this.dueDate,
    required this.status,
    this.blockedById,
    required this.sortOrder,
    this.blockedByTitle,
    this.blockedByStatus,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'dueDate': dueDate.toIso8601String(),
      'status': status.label,
      'blockedById': blockedById,
      'sortOrder': sortOrder,
    };
  }

  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'] as int?,
      title: map['title'] as String,
      description: map['description'] as String,
      dueDate: DateTime.parse(map['dueDate'] as String),
      status: TaskStatus.fromString(map['status'] as String),
      blockedById: map['blockedById'] as int?,
      sortOrder: map['sortOrder'] as int,
      blockedByTitle: map['blockedByTitle'] as String?,
      blockedByStatus: map['blockedByStatus'] != null 
          ? TaskStatus.fromString(map['blockedByStatus'] as String) 
          : null,
    );
  }

  Task copyWith({
    int? id,
    String? title,
    String? description,
    DateTime? dueDate,
    TaskStatus? status,
    int? blockedById,
    bool clearBlockedById = false,
    int? sortOrder,
    String? blockedByTitle,
    TaskStatus? blockedByStatus,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      dueDate: dueDate ?? this.dueDate,
      status: status ?? this.status,
      blockedById: clearBlockedById ? null : (blockedById ?? this.blockedById),
      sortOrder: sortOrder ?? this.sortOrder,
      blockedByTitle: blockedByTitle ?? this.blockedByTitle,
      blockedByStatus: blockedByStatus ?? this.blockedByStatus,
    );
  }
}

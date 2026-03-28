import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:flutter/foundation.dart';
import '../models/task.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  static final List<Task> _webTasks = [];
  static int _webIdCounter = 1;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('tasks_db.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    if (kIsWeb) {
      // On web we skip sqlite entirely and use the mock local list
      return _database!; 
    }

    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
CREATE TABLE tasks (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  title TEXT NOT NULL,
  description TEXT NOT NULL,
  dueDate TEXT NOT NULL,
  status TEXT NOT NULL,
  blockedById INTEGER,
  sortOrder INTEGER NOT NULL,
  FOREIGN KEY (blockedById) REFERENCES tasks (id) ON DELETE SET NULL
)
''');
  }

  Future<int> insertTask(Task task) async {
    if (kIsWeb) {
      final newTask = task.copyWith(id: _webIdCounter++);
      _webTasks.add(newTask);
      return newTask.id!;
    }

    final db = await instance.database;
    return await db.insert('tasks', task.toMap());
  }

  Future<List<Task>> getTasks() async {
    if (kIsWeb) {
      final List<Task> result = [];
      _webTasks.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
      
      for (var t1 in _webTasks) {
        String? blockedByTitle;
        TaskStatus? blockedByStatus;
        if (t1.blockedById != null) {
          try {
            final t2 = _webTasks.firstWhere((t) => t.id == t1.blockedById);
            blockedByTitle = t2.title;
            blockedByStatus = t2.status;
          } catch (e) {
            // Un-found dependency
          }
        }
        result.add(t1.copyWith(
          blockedByTitle: blockedByTitle,
          blockedByStatus: blockedByStatus,
        ));
      }
      return result;
    }

    final db = await instance.database;
    
    // Perform a LEFT JOIN to fetch the blockedBy task's title and status
    // so the UI can know if the dependency is met.
    final result = await db.rawQuery('''
      SELECT 
        t1.*, 
        t2.title AS blockedByTitle,
        t2.status AS blockedByStatus
      FROM tasks t1
      LEFT JOIN tasks t2 ON t1.blockedById = t2.id
      ORDER BY t1.sortOrder ASC
    ''');
    
    return result.map((json) => Task.fromMap(json)).toList();
  }

  Future<int> updateTask(Task task) async {
    if (kIsWeb) {
      final index = _webTasks.indexWhere((t) => t.id == task.id);
      if (index != -1) {
        _webTasks[index] = task;
        return 1;
      }
      return 0;
    }

    final db = await instance.database;
    return await db.update(
      'tasks',
      task.toMap(),
      where: 'id = ?',
      whereArgs: [task.id],
    );
  }

  Future<int> deleteTask(int id) async {
    if (kIsWeb) {
      _webTasks.removeWhere((t) => t.id == id);
      return 1;
    }

    final db = await instance.database;
    return await db.delete(
      'tasks',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Batch update sort order for drag and drop
  Future<void> reorderTasks(List<Task> tasks) async {
    if (kIsWeb) {
      for (var i = 0; i < tasks.length; i++) {
        final taskToUpdate = tasks[i];
        final index = _webTasks.indexWhere((t) => t.id == taskToUpdate.id);
        if (index != -1) {
          _webTasks[index] = _webTasks[index].copyWith(sortOrder: i);
        }
      }
      return;
    }

    final db = await instance.database;
    final batch = db.batch();
    for (int i = 0; i < tasks.length; i++) {
        batch.update(
          'tasks',
          {'sortOrder': i},
          where: 'id = ?',
          whereArgs: [tasks[i].id],
        );
    }
    await batch.commit(noResult: true);
  }
}

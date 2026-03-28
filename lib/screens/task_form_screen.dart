import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../models/task.dart';
import '../providers/task_provider.dart';
import '../providers/draft_provider.dart';

class TaskFormScreen extends ConsumerStatefulWidget {
  final Task? existingTask;

  const TaskFormScreen({super.key, this.existingTask});

  @override
  ConsumerState<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends ConsumerState<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();
  
  late TextEditingController _titleController;
  late TextEditingController _descController;
  
  DateTime _dueDate = DateTime.now().add(const Duration(days: 1));
  TaskStatus _status = TaskStatus.todo;
  int? _blockedById;

  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    String initialTitle = widget.existingTask?.title ?? '';
    String initialDesc = widget.existingTask?.description ?? '';

    if (widget.existingTask == null) {
      final draft = ref.read(draftProvider);
      initialTitle = draft.title;
      initialDesc = draft.description;
    }

    _titleController = TextEditingController(text: initialTitle);
    _descController = TextEditingController(text: initialDesc);
    
    if (widget.existingTask == null) {
      _titleController.addListener(_saveDraft);
      _descController.addListener(_saveDraft);
    }
    
    if (widget.existingTask != null) {
      _dueDate = widget.existingTask!.dueDate;
      _status = widget.existingTask!.status;
      _blockedById = widget.existingTask!.blockedById;
    }
  }

  void _saveDraft() {
    ref.read(draftProvider.notifier).updateDraft(
      _titleController.text,
      _descController.text,
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _pickDueDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _dueDate = picked;
      });
    }
  }

  Future<void> _saveTask() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() {
      _isSaving = true;
    });

    // Simulated 2-second delay as required
    await Future.delayed(const Duration(seconds: 2));

    final isNew = widget.existingTask == null;
    final task = Task(
      id: widget.existingTask?.id,
      title: _titleController.text.trim(),
      description: _descController.text.trim(),
      dueDate: _dueDate,
      status: _status,
      blockedById: _blockedById,
      sortOrder: widget.existingTask?.sortOrder ?? 0,
    );

    if (isNew) {
      await ref.read(taskListProvider.notifier).addTask(task);
      ref.read(draftProvider.notifier).clearDraft();
    } else {
      await ref.read(taskListProvider.notifier).updateTask(task);
    }

    if (mounted) {
      setState(() {
        _isSaving = false;
      });
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Collect all tasks to populate the "Blocked By" dropdown, excluding the current one
    final allTasksAsync = ref.watch(taskListProvider);
    final allTasks = allTasksAsync.valueOrNull ?? [];
    final availableBlockers = allTasks.where((t) => t.id != widget.existingTask?.id).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existingTask == null ? 'New Task' : 'Edit Task'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Title',
                  border: OutlineInputBorder(),
                ),
                validator: (val) => val == null || val.trim().isEmpty ? 'Title is required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descController,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
                validator: (val) => val == null || val.trim().isEmpty ? 'Description is required' : null,
              ),
              const SizedBox(height: 16),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Due Date'),
                subtitle: Text(DateFormat.yMMMd().format(_dueDate)),
                trailing: const Icon(Icons.calendar_today),
                onTap: _isSaving ? null : _pickDueDate,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<TaskStatus>(
                value: _status,
                decoration: const InputDecoration(
                  labelText: 'Status',
                  border: OutlineInputBorder(),
                ),
                items: TaskStatus.values.map((s) {
                  return DropdownMenuItem(
                    value: s,
                    child: Text(s.label),
                  );
                }).toList(),
                onChanged: _isSaving ? null : (val) {
                  if (val != null) {
                    setState(() => _status = val);
                  }
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int?>(
                value: _blockedById,
                decoration: const InputDecoration(
                  labelText: 'Blocked By (Optional)',
                  border: OutlineInputBorder(),
                ),
                items: [
                  const DropdownMenuItem<int?>(
                    value: null,
                    child: Text('None'),
                  ),
                  ...availableBlockers.map((t) {
                    return DropdownMenuItem<int?>(
                      value: t.id,
                      child: Text(t.title),
                    );
                  }),
                ],
                onChanged: _isSaving ? null : (val) {
                  setState(() {
                    _blockedById = val;
                  });
                },
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _isSaving ? null : _saveTask,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: _isSaving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Save Task', style: TextStyle(fontSize: 16)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

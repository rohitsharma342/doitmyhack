import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../config/theme.dart';
import '../models/task.dart';
import '../providers/task_provider.dart';
import '../data/static_data.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_dropdown.dart';
import '../widgets/loading_overlay.dart';

class TaskDetailScreen extends StatefulWidget {
  final Task? task;

  const TaskDetailScreen({super.key, this.task});

  @override
  State<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends State<TaskDetailScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late DateTime _dueDate;
  late String _status;
  late String _assignedTo;
  late String _priority;
  bool _isEditing = false;
  bool _isLoading = false;
  bool _isNew = false;

  @override
  void initState() {
    super.initState();
    _isNew = widget.task == null;
    _isEditing = _isNew;
    _titleController = TextEditingController(text: widget.task?.title ?? '');
    _descriptionController =
        TextEditingController(text: widget.task?.description ?? '');
    _dueDate = widget.task?.dueDate ?? DateTime.now().add(const Duration(days: 7));
    _status = widget.task?.status ?? 'Pending';
    _assignedTo = widget.task?.assignedTo.isNotEmpty == true
        ? widget.task!.assignedTo
        : StaticData.teamMembers.first;
    _priority = widget.task?.priority ?? 'Medium';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppTheme.primaryColor,
              surface: AppTheme.surfaceColor,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _dueDate = picked);
    }
  }

  Future<void> _saveTask() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      final taskProvider = context.read<TaskProvider>();
      final task = Task(
        id: widget.task?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        dueDate: _dueDate,
        status: _status,
        assignedTo: _assignedTo,
        priority: _priority,
        createdAt: widget.task?.createdAt ?? DateTime.now(),
      );

      if (_isNew) {
        await taskProvider.addTask(task);
      } else {
        await taskProvider.updateTask(task);
      }

      setState(() {
        _isLoading = false;
        _isEditing = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_isNew ? 'Task created' : 'Task updated'),
            backgroundColor: AppTheme.successColor,
          ),
        );
        if (_isNew) Navigator.pop(context);
      }
    }
  }

  Future<void> _deleteTask() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.surfaceColor,
        title: const Text(
          'Delete Task',
          style: TextStyle(color: AppTheme.textPrimary),
        ),
        content: const Text(
          'Are you sure you want to delete this task? This action cannot be undone.',
          style: TextStyle(color: AppTheme.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.errorColor,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && widget.task != null) {
      setState(() => _isLoading = true);
      await context.read<TaskProvider>().deleteTask(widget.task!.id);
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Task deleted'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return LoadingOverlay(
      isLoading: _isLoading,
      child: Scaffold(
        backgroundColor: AppTheme.backgroundColor,
        appBar: AppBar(
          title: Text(_isNew ? 'New Task' : 'Task Details'),
          actions: [
            if (!_isNew && !_isEditing)
              IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () => setState(() => _isEditing = true),
              ),
            if (!_isNew)
              IconButton(
                icon: const Icon(Icons.delete, color: AppTheme.errorColor),
                onPressed: _deleteTask,
              ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppTheme.cardColor,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryColor.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.task_alt,
                          color: AppTheme.primaryColor,
                          size: 32,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _isNew ? 'Create New Task' : 'Task Information',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _isNew
                                  ? 'Fill in the details below'
                                  : 'Created ${DateFormat('MMM dd, yyyy').format(widget.task!.createdAt)}',
                              style: const TextStyle(
                                fontSize: 14,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ).animate().fadeIn().slideY(begin: -0.1),
                const SizedBox(height: 24),
                CustomTextField(
                  controller: _titleController,
                  label: 'Task Title',
                  hint: 'Enter task title',
                  prefixIcon: Icons.title,
                  enabled: _isEditing,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Task title is required';
                    }
                    return null;
                  },
                ).animate().fadeIn(delay: const Duration(milliseconds: 100)),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _descriptionController,
                  label: 'Description',
                  hint: 'Enter task description',
                  maxLines: 4,
                  enabled: _isEditing,
                ).animate().fadeIn(delay: const Duration(milliseconds: 150)),
                const SizedBox(height: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Due Date',
                      style: TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: _isEditing ? _selectDate : null,
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceColor,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppTheme.cardColor),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.calendar_today,
                              color: AppTheme.textSecondary,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              DateFormat('EEEE, MMMM dd, yyyy').format(_dueDate),
                              style: const TextStyle(
                                color: AppTheme.textPrimary,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ).animate().fadeIn(delay: const Duration(milliseconds: 200)),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: CustomDropdown(
                        label: 'Status',
                        value: _status,
                        items: StaticData.taskStatuses,
                        enabled: _isEditing,
                        onChanged: (value) {
                          if (value != null) setState(() => _status = value);
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: CustomDropdown(
                        label: 'Priority',
                        value: _priority,
                        items: StaticData.priorities,
                        enabled: _isEditing,
                        onChanged: (value) {
                          if (value != null) setState(() => _priority = value);
                        },
                      ),
                    ),
                  ],
                ).animate().fadeIn(delay: const Duration(milliseconds: 250)),
                const SizedBox(height: 16),
                CustomDropdown(
                  label: 'Assigned To',
                  value: _assignedTo,
                  items: StaticData.teamMembers,
                  enabled: _isEditing,
                  onChanged: (value) {
                    if (value != null) setState(() => _assignedTo = value);
                  },
                ).animate().fadeIn(delay: const Duration(milliseconds: 300)),
                const SizedBox(height: 32),
                if (_isEditing)
                  Row(
                    children: [
                      if (!_isNew)
                        Expanded(
                          child: CustomButton(
                            text: 'Cancel',
                            isOutlined: true,
                            onPressed: () {
                              setState(() {
                                _isEditing = false;
                                _titleController.text =
                                    widget.task?.title ?? '';
                                _descriptionController.text =
                                    widget.task?.description ?? '';
                                _dueDate = widget.task?.dueDate ??
                                    DateTime.now().add(const Duration(days: 7));
                                _status = widget.task?.status ?? 'Pending';
                                _assignedTo = widget.task?.assignedTo ??
                                    StaticData.teamMembers.first;
                                _priority = widget.task?.priority ?? 'Medium';
                              });
                            },
                          ),
                        ),
                      if (!_isNew) const SizedBox(width: 16),
                      Expanded(
                        child: CustomButton(
                          text: _isNew ? 'Create Task' : 'Save Changes',
                          onPressed: _saveTask,
                        ),
                      ),
                    ],
                  ).animate().fadeIn(delay: const Duration(milliseconds: 350)),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
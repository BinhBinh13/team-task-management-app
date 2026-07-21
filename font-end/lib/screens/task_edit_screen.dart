import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../controllers/auth_controller.dart';
import '../controllers/project_member_controller.dart';
import '../controllers/project_task_controller.dart';
import '../models/task_model.dart';

class TaskEditScreen extends StatefulWidget {
  const TaskEditScreen(
      {super.key, required this.projectId, required this.existing});

  final int projectId;
  final TaskModel existing;

  @override
  State<TaskEditScreen> createState() => _TaskEditScreenState();
}

class _TaskEditScreenState extends State<TaskEditScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  late String _priority;
  late String _type;
  DateTime? _plannedStart;
  DateTime? _plannedEnd;
  int? _assigneeUserId;
  int? _supervisorUserId;
  String? _supervisorName;
  bool _saving = false;
  String? _errorMessage;

  late bool _datesLocked;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _nameController.text = existing.taskName;
    _descController.text = existing.description ?? '';
    _priority = existing.priority ?? 'Medium';
    _type = existing.type ?? 'Feature';
    _plannedStart = existing.plannedStartDate;
    _plannedEnd = existing.plannedEndDate;
    _assigneeUserId = existing.assigneeUserId;
    _datesLocked = existing.assigneeUserId != null;
    final currentUser = context.read<AuthController>().currentUser;
    _supervisorUserId = currentUser?.userId;
    _supervisorName = currentUser?.fullName;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
            create: (_) =>
                ProjectMemberController()..refresh(widget.projectId)),
        ChangeNotifierProvider(create: (_) => ProjectTaskController()),
      ],
      child: Scaffold(
        appBar: AppBar(title: const Text('Edit task')),
        body: Consumer<ProjectMemberController>(
          builder: (context, memberController, _) {
            return Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(labelText: 'Task name'),
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _descController,
                    decoration: const InputDecoration(labelText: 'Description'),
                    maxLines: 3,
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _priority,
                    decoration: const InputDecoration(labelText: 'Priority'),
                    items: const ['Low', 'Medium', 'High']
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (v) =>
                        setState(() => _priority = v ?? _priority),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _type,
                    decoration: const InputDecoration(labelText: 'Type'),
                    items: const ['Feature', 'Bug', 'Chore']
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (v) => setState(() => _type = v ?? _type),
                  ),
                  const SizedBox(height: 12),
                  _buildDatePicker(
                    context,
                    'Planned start date',
                    _plannedStart,
                    (d) => setState(() => _plannedStart = d),
                    firstDate: _today(),
                    enabled: !_datesLocked,
                  ),
                  const SizedBox(height: 12),
                  _buildDatePicker(
                    context,
                    'Planned end date',
                    _plannedEnd,
                    (d) => setState(() => _plannedEnd = d),
                    firstDate: _plannedStart ?? _today(),
                    enabled: !_datesLocked,
                  ),
                  if (_datesLocked) ...[
                    const SizedBox(height: 4),
                    const Text(
                      'Planned dates are locked because this task is already assigned.',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                  const SizedBox(height: 12),
                  _buildMemberDropdown(
                      memberController,
                      'Assignee',
                      _assigneeUserId,
                      (v) => setState(() => _assigneeUserId = v),
                      validator: (v) => v == null ? 'Required' : null),
                  const SizedBox(height: 12),
                  _buildSupervisorField(),
                  if (_errorMessage != null) ...[
                    const SizedBox(height: 12),
                    Text(_errorMessage!,
                        style: const TextStyle(color: Colors.red)),
                  ],
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: _saving ? null : _save,
                    child: _saving
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2))
                        : const Text('Save'),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  DateTime _today() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  Widget _buildDatePicker(BuildContext context, String label, DateTime? value,
      ValueChanged<DateTime> onPicked,
      {DateTime? firstDate, bool enabled = true}) {
    return InkWell(
      onTap: !enabled
          ? null
          : () async {
              final effectiveFirst = firstDate ?? DateTime(2020);
              final initial = (value != null && !value.isBefore(effectiveFirst))
                  ? value
                  : effectiveFirst;
              final picked = await showDatePicker(
                context: context,
                initialDate: initial,
                firstDate: effectiveFirst,
                lastDate: DateTime(2100),
              );
              if (picked != null) onPicked(picked);
            },
      child: InputDecorator(
        decoration: InputDecoration(
            labelText: label,
            enabled: enabled,
            suffixIcon: const Icon(Icons.calendar_today)),
        child: Text(value != null
            ? DateFormat('dd/MM/yyyy').format(value)
            : 'Select date'),
      ),
    );
  }

  Widget _buildSupervisorField() {
    return InputDecorator(
      decoration: const InputDecoration(labelText: 'Supervisor'),
      child: Text(_supervisorName ?? '—'),
    );
  }

  Widget _buildMemberDropdown(ProjectMemberController controller, String label,
      int? value, ValueChanged<int?> onChanged,
      {String? Function(int?)? validator}) {
    return DropdownButtonFormField<int?>(
      value: value,
      decoration: InputDecoration(labelText: label),
      validator: validator,
      hint: const Text('Select member'),
      items: [
        ...controller.members.map((m) =>
            DropdownMenuItem<int?>(value: m.userId, child: Text(m.fullName))),
      ],
      onChanged: onChanged,
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_plannedStart == null || _plannedEnd == null) {
      setState(() => _errorMessage = 'Planned start/end dates are required');
      return;
    }
    if (_assigneeUserId == null) {
      setState(() => _errorMessage = 'Assignee is required');
      return;
    }
    if (_supervisorUserId == null) {
      setState(() => _errorMessage = 'Supervisor is required');
      return;
    }
    setState(() {
      _saving = true;
      _errorMessage = null;
    });
    final controller = context.read<ProjectTaskController>();
    final ok = await controller.updateTask(
      taskId: widget.existing.taskId,
      taskName: _nameController.text.trim(),
      description: _descController.text.trim(),
      priority: _priority,
      type: _type,
      plannedStartDate: _datesLocked ? null : _plannedStart,
      plannedEndDate: _datesLocked ? null : _plannedEnd,
      assigneeUserId: _assigneeUserId,
      supervisorUserId: _supervisorUserId,
    );
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop();
    } else {
      setState(() {
        _saving = false;
        _errorMessage = controller.errorMessage ?? 'Cannot update task';
      });
    }
  }
}

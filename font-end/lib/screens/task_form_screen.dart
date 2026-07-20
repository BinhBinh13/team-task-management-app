import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../controllers/project_member_controller.dart';
import '../models/task_model.dart';
import '../services/project_task_service.dart';

class TaskFormScreen extends StatefulWidget {
  const TaskFormScreen({super.key, required this.projectId, this.existing});

  final int projectId;
  final TaskModel? existing;

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _service = ProjectTaskService();
  late final TextEditingController _nameController;
  late final TextEditingController _descController;
  String _priority = 'Medium';
  String _type = 'Feature';
  DateTime? _plannedStart;
  DateTime? _plannedEnd;
  int? _assigneeUserId;
  int? _supervisorUserId;
  bool _saving = false;
  String? _errorMessage;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _nameController = TextEditingController(text: existing?.taskName ?? '');
    _descController = TextEditingController(text: existing?.description ?? '');
    _priority = existing?.priority ?? 'Medium';
    _type = existing?.type ?? 'Feature';
    _plannedStart = existing?.plannedStartDate;
    _plannedEnd = existing?.plannedEndDate;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ProjectMemberController()..refresh(widget.projectId),
      child: Scaffold(
        appBar: AppBar(title: Text(_isEdit ? 'Edit task' : 'Create task')),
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
                    validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _descController,
                    decoration: const InputDecoration(labelText: 'Description'),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _priority,
                    decoration: const InputDecoration(labelText: 'Priority'),
                    items: const ['Low', 'Medium', 'High']
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (v) => setState(() => _priority = v ?? _priority),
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
                  _buildDatePicker(context, 'Planned start', _plannedStart, (d) => setState(() => _plannedStart = d)),
                  const SizedBox(height: 12),
                  _buildDatePicker(context, 'Planned end', _plannedEnd, (d) => setState(() => _plannedEnd = d)),
                  const SizedBox(height: 12),
                  _buildMemberDropdown(memberController, 'Assignee', _assigneeUserId, (v) => setState(() => _assigneeUserId = v)),
                  const SizedBox(height: 12),
                  _buildMemberDropdown(memberController, 'Supervisor', _supervisorUserId, (v) => setState(() => _supervisorUserId = v)),
                  if (_errorMessage != null) ...[
                    const SizedBox(height: 12),
                    Text(_errorMessage!, style: const TextStyle(color: Colors.red)),
                  ],
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: _saving ? null : _save,
                    child: _saving
                        ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
                        : Text(_isEdit ? 'Save' : 'Create'),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildDatePicker(BuildContext context, String label, DateTime? value, ValueChanged<DateTime> onPicked) {
    return InkWell(
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: value ?? DateTime.now(),
          firstDate: DateTime(2020),
          lastDate: DateTime(2100),
        );
        if (picked != null) onPicked(picked);
      },
      child: InputDecorator(
        decoration: InputDecoration(labelText: label, suffixIcon: const Icon(Icons.calendar_today)),
        child: Text(value != null ? DateFormat('dd/MM/yyyy').format(value) : 'Select date'),
      ),
    );
  }

  Widget _buildMemberDropdown(ProjectMemberController controller, String label, int? value, ValueChanged<int?> onChanged) {
    return DropdownButtonFormField<int?>(
      initialValue: value,
      decoration: InputDecoration(labelText: label),
      items: [
        DropdownMenuItem<int?>(value: null, child: Text(_isEdit ? '(keep current)' : '(unassigned)')),
        ...controller.members.map((m) => DropdownMenuItem<int?>(value: m.userId, child: Text(m.fullName))),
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
    setState(() {
      _saving = true;
      _errorMessage = null;
    });
    try {
      if (_isEdit) {
        await _service.updateTask(
          widget.existing!.taskId,
          taskName: _nameController.text.trim(),
          description: _descController.text.trim(),
          priority: _priority,
          type: _type,
          plannedStartDate: _plannedStart,
          plannedEndDate: _plannedEnd,
          assigneeUserId: _assigneeUserId,
          supervisorUserId: _supervisorUserId,
        );
      } else {
        await _service.createTask(
          projectId: widget.projectId,
          taskName: _nameController.text.trim(),
          description: _descController.text.trim(),
          priority: _priority,
          type: _type,
          plannedStartDate: _plannedStart!,
          plannedEndDate: _plannedEnd!,
          assigneeUserId: _assigneeUserId,
          supervisorUserId: _supervisorUserId,
        );
      }
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      setState(() {
        _saving = false;
        _errorMessage = _isEdit ? 'Cannot update task' : 'Cannot create task';
      });
    }
  }
}

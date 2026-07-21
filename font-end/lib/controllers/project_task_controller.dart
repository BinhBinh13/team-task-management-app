import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';

import '../models/task_model.dart';
import '../services/project_task_service.dart';

class ProjectTaskController extends ChangeNotifier {
  final ProjectTaskService _service = ProjectTaskService();

  final List<TaskModel> tasks = [];
  bool loading = false;
  String? errorMessage;

  Future<void> refresh(int projectId) async {
    loading = true;
    errorMessage = null;
    notifyListeners();
    try {
      final result = await _service.getTasks(projectId);
      tasks
        ..clear()
        ..addAll(result);
    } on DioException catch (e) {
      errorMessage = _messageOf(e, 'Cannot load tasks');
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteTask(int projectId, int taskId) async {
    errorMessage = null;
    try {
      await _service.deleteTask(taskId);
      tasks.removeWhere((t) => t.taskId == taskId);
      notifyListeners();
      return true;
    } on DioException catch (e) {
      errorMessage = _messageOf(e, 'Cannot delete task');
      notifyListeners();
      return false;
    }
  }

  Future<bool> createTask({
    required int projectId,
    required String taskName,
    String? description,
    String? priority,
    String? type,
    required DateTime plannedStartDate,
    required DateTime plannedEndDate,
    int? assigneeUserId,
    int? supervisorUserId,
  }) async {
    errorMessage = null;
    final dateError =
        _validatePlannedDates(plannedStartDate, plannedEndDate);
    if (dateError != null) {
      errorMessage = dateError;
      notifyListeners();
      return false;
    }
    try {
      await _service.createTask(
        projectId: projectId,
        taskName: taskName,
        description: description,
        priority: priority,
        type: type,
        plannedStartDate: plannedStartDate,
        plannedEndDate: plannedEndDate,
        assigneeUserId: assigneeUserId,
        supervisorUserId: supervisorUserId,
      );
      return true;
    } on DioException catch (e) {
      errorMessage = _messageOf(e, 'Cannot create task');
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateTask({
    required int taskId,
    String? taskName,
    String? description,
    String? priority,
    String? type,
    DateTime? plannedStartDate,
    DateTime? plannedEndDate,
    int? assigneeUserId,
    int? supervisorUserId,
  }) async {
    errorMessage = null;
    if (plannedStartDate != null && plannedEndDate != null) {
      final dateError =
          _validatePlannedDates(plannedStartDate, plannedEndDate);
      if (dateError != null) {
        errorMessage = dateError;
        notifyListeners();
        return false;
      }
    }
    try {
      await _service.updateTask(
        taskId,
        taskName: taskName,
        description: description,
        priority: priority,
        type: type,
        plannedStartDate: plannedStartDate,
        plannedEndDate: plannedEndDate,
        assigneeUserId: assigneeUserId,
        supervisorUserId: supervisorUserId,
      );
      return true;
    } on DioException catch (e) {
      errorMessage = _messageOf(e, 'Cannot update task');
      notifyListeners();
      return false;
    }
  }

  String? _validatePlannedDates(DateTime start, DateTime end) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    if (start.isBefore(today)) {
      return 'Planned start date must not be earlier than today';
    }
    if (end.isBefore(start)) {
      return 'Planned end date must be on or after planned start date';
    }
    return null;
  }

  String _messageOf(DioException e, String fallback) {
    final message = e.response?.data is Map ? e.response?.data['message'] : null;
    return message?.toString() ?? fallback;
  }
}

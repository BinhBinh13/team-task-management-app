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

  String _messageOf(DioException e, String fallback) {
    final message = e.response?.data is Map ? e.response?.data['message'] : null;
    return message?.toString() ?? fallback;
  }
}

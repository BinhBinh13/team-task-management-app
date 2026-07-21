import '../core/network/api_client.dart';
import '../models/task_model.dart';

class ProjectTaskService {
  final _dio = ApiClient.instance.dio;

  Future<List<TaskModel>> getTasks(int projectId) async {
    final response = await _dio.get('/tasks', queryParameters: {'projectId': projectId});
    final content = response.data['data'] as List<dynamic>;
    return content.map((e) => TaskModel.fromJson(e)).toList();
  }

  Future<void> createTask({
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
    await _dio.post('/tasks', data: {
      'projectId': projectId,
      'taskName': taskName,
      'description': description,
      'priority': priority,
      'type': type,
      'plannedStartDate': _formatDate(plannedStartDate),
      'plannedEndDate': _formatDate(plannedEndDate),
      'assigneeUserId': assigneeUserId,
      'supervisorUserId': supervisorUserId,
    });
  }

  Future<void> updateTask(
    int taskId, {
    String? taskName,
    String? description,
    String? priority,
    String? type,
    String? status,
    DateTime? plannedStartDate,
    DateTime? plannedEndDate,
    int? assigneeUserId,
    int? supervisorUserId,
    bool clearAssignee = false,
    bool clearSupervisor = false,
  }) async {
    await _dio.put('/tasks/$taskId', data: {
      if (taskName != null) 'taskName': taskName,
      if (description != null) 'description': description,
      if (priority != null) 'priority': priority,
      if (type != null) 'type': type,
      if (status != null) 'status': status,
      if (plannedStartDate != null) 'plannedStartDate': _formatDate(plannedStartDate),
      if (plannedEndDate != null) 'plannedEndDate': _formatDate(plannedEndDate),
      if (clearAssignee) 'clearAssignee': true
      else if (assigneeUserId != null) 'assigneeUserId': assigneeUserId,
      if (clearSupervisor) 'clearSupervisor': true
      else if (supervisorUserId != null) 'supervisorUserId': supervisorUserId,
    });
  }

  Future<void> deleteTask(int taskId) async {
    await _dio.delete('/tasks/$taskId');
  }

  String _formatDate(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}

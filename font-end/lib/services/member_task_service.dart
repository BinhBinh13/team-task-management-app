import '../core/network/api_client.dart';
import '../models/task_detail_model.dart';

class MemberTaskService {
  final _dio = ApiClient.instance.dio;

  Future<TaskDetailModel> getTaskDetail(int taskId) async {
    final response = await _dio.get('/tasks/$taskId');
    return TaskDetailModel.fromJson(response.data['data']);
  }

  Future<void> updateTaskStatus(int taskId, String status) async {
    await _dio.patch('/tasks/$taskId/status', data: {'status': status});
  }

  // Post bình luận note công việc (dùng chung endpoint /comments đã hoạt động thật với DB qua bảng task_comment)
  Future<void> addTaskComment(int taskId, String comment) async {
    await _dio.post('/tasks/$taskId/comments', data: {'content': comment});
  }
}

import '../core/network/api_client.dart';
import '../models/task_detail_model.dart';
import '../models/assignment_request_model.dart';

class MemberTaskService {
  final _dio = ApiClient.instance.dio; // Kế thừa cấu hình interceptor bảo mật[cite: 13]

  // Lấy chi tiết Task bao gồm danh sách thành viên tham gia
  Future<TaskDetailModel> getTaskDetail(int taskId) async {
    final response = await _dio.get('/tasks/$taskId');
    return TaskDetailModel.fromJson(response.data['data']);
  }

  // Team Member cập nhật trạng thái Task (Trigger DB tự xử lý actual_start/end_date)
  Future<void> updateTaskStatus(int taskId, String status) async {
    await _dio.patch('/tasks/$taskId/status', data: {'status': status});
  }

  // Post bình luận note công việc thông qua luồng đính kèm/nội dung note công việc
  Future<void> addTaskComment(int taskId, String comment) async {
    await _dio.post('/tasks/$taskId/attachments', data: {'comment': comment});
  }

  // Xem các yêu cầu nhận việc được Manager gửi tới
  Future<List<AssignmentRequestModel>> getMyAssignmentRequests() async {
    final response = await _dio.get('/assignment-requests', queryParameters: {'status': 'Pending'});
    final content = response.data['data']['content'] as List<dynamic>;
    return content.map((e) => AssignmentRequestModel.fromJson(e)).toList();
  }

  // Phản hồi yêu cầu (Chấp nhận hoặc Từ chối)
  Future<void> respondToAssignment(int requestId, String status) async {
    await _dio.patch('/assignment-requests/$requestId', data: {'status': status});
  }
}
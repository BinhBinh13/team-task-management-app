import 'package:flutter/material.dart';
import '../models/task_detail_model.dart';
import '../services/member_task_service.dart';

class TaskDetailController extends ChangeNotifier {
  final _service = MemberTaskService();
  
  TaskDetailModel? task;
  bool loading = false;
  String? errorMessage;

  Future<void> loadTaskDetail(int taskId) async {
    loading = true;
    errorMessage = null;
    notifyListeners();
    try {
      task = await _service.getTaskDetail(taskId);
    } catch (e) {
      errorMessage = 'Không thể lấy dữ liệu chi tiết công việc';
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<bool> changeStatus(int taskId, String newStatus) async {
    try {
      await _service.updateTaskStatus(taskId, newStatus);
      await loadTaskDetail(taskId); // Tải lại để cập nhật Ngày thực tế (Actual Date) tự sinh từ DB Triggers
      return true;
    } catch (e) {
      errorMessage = 'Lỗi hệ thống khi cập nhật trạng thái';
      notifyListeners();
      return false;
    }
  }

  Future<bool> addComment(int taskId, String content) async {
    try {
      await _service.addTaskComment(taskId, content);
      await loadTaskDetail(taskId); // Tải lại để bình luận mới hiện ngay trong danh sách
      return true;
    } catch (e) {
      errorMessage = 'Lỗi khi gửi bình luận';
      notifyListeners();
      return false;
    }
  }
}
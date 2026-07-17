import 'package:flutter/material.dart';
import '../models/assignment_request_model.dart';
import '../services/member_task_service.dart';

class AssignmentController extends ChangeNotifier {
  final _service = MemberTaskService();
  
  List<AssignmentRequestModel> requests = [];
  bool loading = false;

  Future<void> fetchRequests() async {
    loading = true;
    notifyListeners();
    try {
      requests = await _service.getMyAssignmentRequests();
    } catch (_) {
      requests = [];
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> handleResponse(int requestId, String status) async {
    try {
      await _service.respondToAssignment(requestId, status);
      requests.removeWhere((req) => req.requestId == requestId); // Xóa nhanh khỏi UI sau khi phản hồi
      notifyListeners();
    } catch (_) {}
  }
}
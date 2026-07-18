import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';

import '../models/project_member_model.dart';
import '../services/project_member_service.dart';

class ProjectMemberController extends ChangeNotifier {
  final ProjectMemberService _service = ProjectMemberService();

  final List<ProjectMemberModel> members = [];
  bool loading = false;
  String? errorMessage;

  Future<void> refresh(int projectId) async {
    loading = true;
    errorMessage = null;
    notifyListeners();
    try {
      final result = await _service.getMembers(projectId);
      members
        ..clear()
        ..addAll(result);
    } on DioException catch (e) {
      errorMessage = _messageOf(e, 'Cannot load members');
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<bool> addMember(int projectId, int userId) async {
    errorMessage = null;
    try {
      final member = await _service.addMember(projectId, userId);
      members.add(member);
      notifyListeners();
      return true;
    } on DioException catch (e) {
      errorMessage = _messageOf(e, 'Cannot add member');
      notifyListeners();
      return false;
    }
  }

  Future<bool> removeMember(int projectId, int userId) async {
    errorMessage = null;
    try {
      await _service.removeMember(projectId, userId);
      members.removeWhere((m) => m.userId == userId);
      notifyListeners();
      return true;
    } on DioException catch (e) {
      errorMessage = _messageOf(e, 'Cannot remove member');
      notifyListeners();
      return false;
    }
  }

  String _messageOf(DioException e, String fallback) {
    final message = e.response?.data is Map ? e.response?.data['message'] : null;
    return message?.toString() ?? fallback;
  }
}

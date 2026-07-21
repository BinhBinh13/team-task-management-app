import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';

import '../models/project_model.dart';
import '../services/project_service.dart';

class ProjectController extends ChangeNotifier {
  final ProjectService _service = ProjectService();

  final List<ProjectModel> projects = [];
  bool loading = false;
  String? errorMessage;

  Future<void> refresh() async {
    loading = true;
    errorMessage = null;
    notifyListeners();
    try {
      final result = await _service.getProjects();
      projects
        ..clear()
        ..addAll(result);
    } on DioException catch (e) {
      errorMessage = _messageOf(e, 'Cannot load projects');
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<bool> createProject(String projectName) async {
    errorMessage = null;
    try {
      final project = await _service.createProject(projectName);
      projects.add(project);
      notifyListeners();
      return true;
    } on DioException catch (e) {
      errorMessage = _messageOf(e, 'Cannot create project');
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateProject(int projectId, String projectName) async {
    errorMessage = null;
    try {
      final updated = await _service.updateProject(projectId, projectName);
      final index = projects.indexWhere((p) => p.projectId == projectId);
      if (index != -1) projects[index] = updated;
      notifyListeners();
      return true;
    } on DioException catch (e) {
      errorMessage = _messageOf(e, 'Cannot update project');
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteProject(int projectId) async {
    errorMessage = null;
    try {
      await _service.deleteProject(projectId);
      projects.removeWhere((p) => p.projectId == projectId);
      notifyListeners();
      return true;
    } on DioException catch (e) {
      errorMessage = _messageOf(e, 'Cannot delete project');
      notifyListeners();
      return false;
    }
  }

  String _messageOf(DioException e, String fallback) {
    final message = e.response?.data is Map ? e.response?.data['message'] : null;
    return message?.toString() ?? fallback;
  }
}

import '../core/network/api_client.dart';
import '../models/project_model.dart';

class ProjectService {
  final _dio = ApiClient.instance.dio;

  Future<List<ProjectModel>> getProjects() async {
    final response = await _dio.get('/projects');
    final content = response.data['data'] as List<dynamic>;
    return content.map((e) => ProjectModel.fromJson(e)).toList();
  }

  Future<ProjectModel> createProject(String projectName) async {
    final response = await _dio.post('/projects', data: {'projectName': projectName});
    return ProjectModel.fromJson(response.data['data']);
  }

  Future<ProjectModel> getProject(int projectId) async {
    final response = await _dio.get('/projects/$projectId');
    return ProjectModel.fromJson(response.data['data']);
  }

  Future<ProjectModel> updateProject(int projectId, String projectName) async {
    final response = await _dio.put('/projects/$projectId', data: {'projectName': projectName});
    return ProjectModel.fromJson(response.data['data']);
  }

  Future<void> deleteProject(int projectId) async {
    await _dio.delete('/projects/$projectId');
  }
}

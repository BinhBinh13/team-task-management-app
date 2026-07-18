import '../core/network/api_client.dart';
import '../models/project_member_model.dart';

class ProjectMemberService {
  final _dio = ApiClient.instance.dio;

  Future<List<ProjectMemberModel>> getMembers(int projectId, {int page = 0, int size = 50}) async {
    final response = await _dio.get('/projects/$projectId/members', queryParameters: {'page': page, 'size': size});
    final content = response.data['data']['content'] as List<dynamic>;
    return content.map((e) => ProjectMemberModel.fromJson(e)).toList();
  }

  Future<ProjectMemberModel> addMember(int projectId, int userId) async {
    final response = await _dio.post('/projects/$projectId/members', data: {'userId': userId});
    return ProjectMemberModel.fromJson(response.data['data']);
  }

  Future<void> removeMember(int projectId, int userId) async {
    await _dio.delete('/projects/$projectId/members/$userId');
  }
}

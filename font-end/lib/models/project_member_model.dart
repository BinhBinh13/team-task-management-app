class ProjectMemberModel {
  final int projectMemberId;
  final int userId;
  final String fullName;
  final String email;
  final String? phone;
  final String? avatarUrl;
  final String? role;

  ProjectMemberModel.fromJson(Map<String, dynamic> json)
      : projectMemberId = json['projectMemberId'],
        userId = json['userId'],
        fullName = json['fullName'] ?? '',
        email = json['email'] ?? '',
        phone = json['phone'],
        avatarUrl = json['avatarUrl'],
        role = json['role'];
}

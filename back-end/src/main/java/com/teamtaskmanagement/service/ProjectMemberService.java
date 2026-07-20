package com.teamtaskmanagement.service;

import com.teamtaskmanagement.dto.response.ProjectMemberResponse;
import java.util.List;

public interface ProjectMemberService {
    List<ProjectMemberResponse> listMembers(Integer projectId);
    ProjectMemberResponse addMember(Integer projectId, Integer userId);
    void removeMember(Integer projectId, Integer userId);
}

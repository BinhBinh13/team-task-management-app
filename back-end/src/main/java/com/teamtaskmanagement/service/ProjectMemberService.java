package com.teamtaskmanagement.service;

import com.teamtaskmanagement.dto.response.PagedResponse;
import com.teamtaskmanagement.dto.response.ProjectMemberResponse;
import org.springframework.data.domain.Pageable;

public interface ProjectMemberService {
    PagedResponse<ProjectMemberResponse> listMembers(Integer projectId, Pageable pageable);
    ProjectMemberResponse addMember(Integer projectId, Integer userId);
    void removeMember(Integer projectId, Integer userId);
}

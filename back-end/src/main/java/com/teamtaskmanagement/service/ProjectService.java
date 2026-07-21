package com.teamtaskmanagement.service;

import com.teamtaskmanagement.dto.response.ProjectResponse;
import java.util.List;

public interface ProjectService {
    List<ProjectResponse> listProjects();
    ProjectResponse createProject(String projectName);
    ProjectResponse getProject(Integer projectId);
    ProjectResponse updateProject(Integer projectId, String projectName);
    void deleteProject(Integer projectId);
}

package com.teamtaskmanagement.controller;

import com.teamtaskmanagement.dto.request.CreateProjectRequest;
import com.teamtaskmanagement.dto.request.UpdateProjectRequest;
import com.teamtaskmanagement.dto.response.ApiResponse;
import com.teamtaskmanagement.dto.response.ProjectResponse;
import com.teamtaskmanagement.service.ProjectService;
import jakarta.validation.Valid;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/v1/projects")
public class ProjectController {
    private final ProjectService projectService;

    public ProjectController(ProjectService projectService) {
        this.projectService = projectService;
    }

    @GetMapping
    public ApiResponse<List<ProjectResponse>> list() {
        return ApiResponse.ok("Success", projectService.listProjects());
    }

    @PostMapping
    @PreAuthorize("hasRole('Manager')")
    public ApiResponse<ProjectResponse> create(@Valid @RequestBody CreateProjectRequest request) {
        return ApiResponse.ok("Project created", projectService.createProject(request.getProjectName()));
    }

    @GetMapping("/{projectId}")
    public ApiResponse<ProjectResponse> get(@PathVariable Integer projectId) {
        return ApiResponse.ok("Success", projectService.getProject(projectId));
    }

    @PutMapping("/{projectId}")
    public ApiResponse<ProjectResponse> update(@PathVariable Integer projectId, @Valid @RequestBody UpdateProjectRequest request) {
        return ApiResponse.ok("Project updated", projectService.updateProject(projectId, request.getProjectName()));
    }

    @DeleteMapping("/{projectId}")
    public ApiResponse<Void> delete(@PathVariable Integer projectId) {
        projectService.deleteProject(projectId);
        return ApiResponse.ok("Project deleted", null);
    }
}

package com.teamtaskmanagement.controller;

import com.teamtaskmanagement.dto.request.AddProjectMemberRequest;
import com.teamtaskmanagement.dto.response.ApiResponse;
import com.teamtaskmanagement.dto.response.ProjectMemberResponse;
import com.teamtaskmanagement.service.ProjectMemberService;
import jakarta.validation.Valid;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/v1/projects/{projectId}/members")
public class ProjectMemberController {
    private final ProjectMemberService projectMemberService;

    public ProjectMemberController(ProjectMemberService projectMemberService) {
        this.projectMemberService = projectMemberService;
    }

    @GetMapping
    public ApiResponse<List<ProjectMemberResponse>> list(@PathVariable Integer projectId) {
        return ApiResponse.ok("Success", projectMemberService.listMembers(projectId));
    }

    @PostMapping
    public ApiResponse<ProjectMemberResponse> add(@PathVariable Integer projectId, @Valid @RequestBody AddProjectMemberRequest request) {
        return ApiResponse.ok("Member added", projectMemberService.addMember(projectId, request.getUserId()));
    }

    @DeleteMapping("/{userId}")
    public ApiResponse<Void> remove(@PathVariable Integer projectId, @PathVariable Integer userId) {
        projectMemberService.removeMember(projectId, userId);
        return ApiResponse.ok("Member removed", null);
    }
}

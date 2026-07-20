package com.teamtaskmanagement.service.impl;

import com.teamtaskmanagement.dto.response.ProjectResponse;
import com.teamtaskmanagement.entity.Project;
import com.teamtaskmanagement.entity.User;
import com.teamtaskmanagement.exception.BusinessException;
import com.teamtaskmanagement.exception.ResourceNotFoundException;
import com.teamtaskmanagement.repository.ProjectMemberRepository;
import com.teamtaskmanagement.repository.ProjectRepository;
import com.teamtaskmanagement.repository.TaskRepository;
import com.teamtaskmanagement.repository.UserRepository;
import com.teamtaskmanagement.service.CurrentUserService;
import com.teamtaskmanagement.service.ProjectAuthorizationService;
import com.teamtaskmanagement.service.ProjectService;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.stream.Collectors;

@Service
public class ProjectServiceImpl implements ProjectService {
    private final ProjectRepository projectRepository;
    private final ProjectMemberRepository projectMemberRepository;
    private final TaskRepository taskRepository;
    private final UserRepository userRepository;
    private final CurrentUserService currentUserService;
    private final ProjectAuthorizationService authorizationService;

    public ProjectServiceImpl(ProjectRepository projectRepository, ProjectMemberRepository projectMemberRepository,
                              TaskRepository taskRepository, UserRepository userRepository,
                              CurrentUserService currentUserService, ProjectAuthorizationService authorizationService) {
        this.projectRepository = projectRepository;
        this.projectMemberRepository = projectMemberRepository;
        this.taskRepository = taskRepository;
        this.userRepository = userRepository;
        this.currentUserService = currentUserService;
        this.authorizationService = authorizationService;
    }

    @Transactional(readOnly = true)
    public List<ProjectResponse> listProjects() {
        Integer userId = currentUserService.getCurrentUserId();
        boolean isManager = "Manager".equals(currentUserService.getCurrentUserRole());
        var projects = isManager ? projectRepository.findByOwnerUserId(userId)
                                  : projectRepository.findByMemberUserId(userId);
        return projects.stream().map(this::toResponse).collect(Collectors.toList());
    }

    @Transactional
    public ProjectResponse createProject(String projectName) {
        User owner = userRepository.findById(currentUserService.getCurrentUserId())
                .orElseThrow(() -> new ResourceNotFoundException("User not found"));
        Project project = new Project();
        project.setProjectName(projectName);
        project.setOwner(owner);
        return toResponse(projectRepository.save(project));
    }

    @Transactional(readOnly = true)
    public ProjectResponse getProject(Integer projectId) {
        authorizationService.checkCanViewProject(projectId, currentUserService.getCurrentUserId());
        Project project = projectRepository.findById(projectId)
                .orElseThrow(() -> new ResourceNotFoundException("Project not found"));
        return toResponse(project);
    }

    @Transactional
    public ProjectResponse updateProject(Integer projectId, String projectName) {
        authorizationService.checkCanManageProject(projectId, currentUserService.getCurrentUserId());
        Project project = projectRepository.findById(projectId)
                .orElseThrow(() -> new ResourceNotFoundException("Project not found"));
        project.setProjectName(projectName);
        return toResponse(projectRepository.save(project));
    }

    @Transactional
    public void deleteProject(Integer projectId) {
        authorizationService.checkCanManageProject(projectId, currentUserService.getCurrentUserId());
        Project project = projectRepository.findById(projectId)
                .orElseThrow(() -> new ResourceNotFoundException("Project not found"));
        if (!taskRepository.findByProjectProjectId(projectId).isEmpty()) {
            throw new BusinessException("Cannot delete project: remove all tasks first");
        }
        if (!projectMemberRepository.findByProjectProjectId(projectId).isEmpty()) {
            throw new BusinessException("Cannot delete project: remove all members first");
        }
        projectRepository.delete(project);
    }

    private ProjectResponse toResponse(Project project) {
        ProjectResponse r = new ProjectResponse();
        r.projectId = project.getProjectId();
        r.projectName = project.getProjectName();
        r.ownerId = project.getOwner() == null ? null : project.getOwner().getUserId();
        r.ownerFullName = project.getOwner() == null ? null : project.getOwner().getFullName();
        return r;
    }
}

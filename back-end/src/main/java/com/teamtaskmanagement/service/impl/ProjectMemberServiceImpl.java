package com.teamtaskmanagement.service.impl;

import com.teamtaskmanagement.dto.response.PagedResponse;
import com.teamtaskmanagement.dto.response.ProjectMemberResponse;
import com.teamtaskmanagement.entity.Project;
import com.teamtaskmanagement.entity.ProjectMember;
import com.teamtaskmanagement.entity.User;
import com.teamtaskmanagement.exception.BusinessException;
import com.teamtaskmanagement.exception.DuplicateResourceException;
import com.teamtaskmanagement.exception.ResourceNotFoundException;
import com.teamtaskmanagement.repository.ProjectMemberRepository;
import com.teamtaskmanagement.repository.ProjectRepository;
import com.teamtaskmanagement.repository.TaskRepository;
import com.teamtaskmanagement.repository.UserRepository;
import com.teamtaskmanagement.service.CurrentUserService;
import com.teamtaskmanagement.service.ProjectAuthorizationService;
import com.teamtaskmanagement.service.ProjectMemberService;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class ProjectMemberServiceImpl implements ProjectMemberService {
    private final ProjectMemberRepository projectMemberRepository;
    private final ProjectRepository projectRepository;
    private final UserRepository userRepository;
    private final TaskRepository taskRepository;
    private final CurrentUserService currentUserService;
    private final ProjectAuthorizationService authorizationService;

    public ProjectMemberServiceImpl(ProjectMemberRepository projectMemberRepository, ProjectRepository projectRepository,
                                    UserRepository userRepository, TaskRepository taskRepository,
                                    CurrentUserService currentUserService, ProjectAuthorizationService authorizationService) {
        this.projectMemberRepository = projectMemberRepository;
        this.projectRepository = projectRepository;
        this.userRepository = userRepository;
        this.taskRepository = taskRepository;
        this.currentUserService = currentUserService;
        this.authorizationService = authorizationService;
    }

    public PagedResponse<ProjectMemberResponse> listMembers(Integer projectId, Pageable pageable) {
        authorizationService.checkCanViewProject(projectId, currentUserService.getCurrentUserId());
        return new PagedResponse<>(projectMemberRepository.findByProjectProjectId(projectId, pageable).map(this::toResponse));
    }

    @Transactional
    public ProjectMemberResponse addMember(Integer projectId, Integer userId) {
        authorizationService.checkCanManageProject(projectId, currentUserService.getCurrentUserId());
        Project project = projectRepository.findById(projectId).orElseThrow(() -> new ResourceNotFoundException("Project not found"));
        User user = userRepository.findById(userId).orElseThrow(() -> new ResourceNotFoundException("User not found"));
        if (projectMemberRepository.existsByProjectProjectIdAndUserUserId(projectId, userId)) {
            throw new DuplicateResourceException("User is already a member of this project");
        }
        ProjectMember member = new ProjectMember();
        member.setProject(project);
        member.setUser(user);
        return toResponse(projectMemberRepository.save(member));
    }

    @Transactional
    public void removeMember(Integer projectId, Integer userId) {
        authorizationService.checkCanManageProject(projectId, currentUserService.getCurrentUserId());
        Project project = projectRepository.findById(projectId).orElseThrow(() -> new ResourceNotFoundException("Project not found"));
        if (project.getOwner() != null && project.getOwner().getUserId().equals(userId)) {
            throw new BusinessException("Manager cannot remove themselves from their own project");
        }
        ProjectMember member = projectMemberRepository.findByProjectProjectIdAndUserUserId(projectId, userId)
                .orElseThrow(() -> new ResourceNotFoundException("Member not found in this project"));
        if (taskRepository.existsByProjectProjectIdAndAssigneeUserId(projectId, userId)) {
            throw new BusinessException("Cannot remove member: reassign or unassign their tasks first");
        }
        projectMemberRepository.delete(member);
    }

    private ProjectMemberResponse toResponse(ProjectMember member) {
        ProjectMemberResponse r = new ProjectMemberResponse();
        User user = member.getUser();
        r.projectMemberId = member.getProjectMemberId();
        r.userId = user.getUserId();
        r.fullName = user.getFullName();
        r.email = user.getEmail();
        r.phone = user.getPhone();
        r.avatarUrl = user.getAvatarUrl();
        r.role = user.getRole() == null ? null : user.getRole().getRoleName();
        return r;
    }
}

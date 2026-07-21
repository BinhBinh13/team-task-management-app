package com.teamtaskmanagement.service.impl;

import com.teamtaskmanagement.dto.request.ChangeTaskStatusRequest;
import com.teamtaskmanagement.dto.request.CreateTaskRequest;
import com.teamtaskmanagement.dto.request.UpdateTaskRequest;
import com.teamtaskmanagement.dto.response.TaskCommentResponse;
import com.teamtaskmanagement.dto.response.TaskDetailResponse;
import com.teamtaskmanagement.dto.response.TaskResponse;
import com.teamtaskmanagement.dto.response.UserSummaryResponse;
import com.teamtaskmanagement.entity.Project;
import com.teamtaskmanagement.entity.Task;
import com.teamtaskmanagement.entity.TaskComment;
import com.teamtaskmanagement.entity.User;
import com.teamtaskmanagement.exception.BusinessException;
import com.teamtaskmanagement.exception.ForbiddenException;
import com.teamtaskmanagement.exception.ResourceNotFoundException;
import com.teamtaskmanagement.repository.ProjectRepository;
import com.teamtaskmanagement.repository.TaskCommentRepository;
import com.teamtaskmanagement.repository.TaskRepository;
import com.teamtaskmanagement.repository.UserRepository;
import com.teamtaskmanagement.service.CurrentUserService;
import com.teamtaskmanagement.service.ProjectAuthorizationService;
import com.teamtaskmanagement.service.TaskService;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;
import java.util.stream.Collectors;

@Service
public class TaskServiceImpl implements TaskService {

    private final TaskRepository taskRepository;
    private final TaskCommentRepository taskCommentRepository;
    private final CurrentUserService currentUserService;
    private final ProjectRepository projectRepository;
    private final UserRepository userRepository;
    private final ProjectAuthorizationService authorizationService;

    public TaskServiceImpl(TaskRepository taskRepository, TaskCommentRepository taskCommentRepository,
                            CurrentUserService currentUserService,
                            ProjectRepository projectRepository, UserRepository userRepository,
                            ProjectAuthorizationService authorizationService) {
        this.taskRepository = taskRepository;
        this.taskCommentRepository = taskCommentRepository;
        this.currentUserService = currentUserService;
        this.projectRepository = projectRepository;
        this.userRepository = userRepository;
        this.authorizationService = authorizationService;
    }

    @Override
    @Transactional(readOnly = true)
    public List<TaskResponse> getActiveTasksByEmail(String email) {
        return taskRepository.findByAssigneeEmailAndStatus(email, "InProgress").stream()
                .map(this::toResponse).collect(Collectors.toList());
    }

    @Override
    @Transactional(readOnly = true)
    public List<TaskResponse> getTaskRequestsByEmail(String email) {
        return taskRepository.findByAssigneeEmailAndStatus(email, "Pending").stream()
                .map(this::toResponse).collect(Collectors.toList());
    }

    @Override
    @Transactional
    public void acceptTask(Integer taskId) {
        Task task = taskRepository.findById(taskId)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy Task với ID: " + taskId));

        task.setStatus("InProgress");
        if (task.getActualStartDate() == null) task.setActualStartDate(LocalDate.now());
        taskRepository.save(task);
    }

    @Override
    @Transactional
    public void declineTask(Integer taskId) {
        Task task = taskRepository.findById(taskId)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy Task với ID: " + taskId));

        task.setStatus("Declined");
        taskRepository.save(task);
    }

    @Override
    @Transactional
    public void addComment(Integer taskId, String content) {
        Task task = taskRepository.findById(taskId)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy Task với ID: " + taskId));
        User author = userRepository.findById(currentUserService.getCurrentUserId())
                .orElseThrow(() -> new ResourceNotFoundException("User not found"));

        TaskComment comment = new TaskComment();
        comment.setTask(task);
        comment.setUser(author);
        comment.setContent(content);
        comment.setCreatedAt(LocalDateTime.now());
        taskCommentRepository.save(comment);
    }

    @Override
    @Transactional(readOnly = true)
    public List<TaskResponse> getTasksByProject(Integer projectId) {
        authorizationService.checkCanViewProject(projectId, currentUserService.getCurrentUserId());
        return taskRepository.findByProjectProjectId(projectId).stream()
                .map(this::toResponse).collect(Collectors.toList());
    }

    @Override
    @Transactional(readOnly = true)
    public TaskDetailResponse getTaskDetail(Integer taskId) {
        Task task = taskRepository.findWithProjectByTaskId(taskId)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy Task với ID: " + taskId));
        if (task.getProject() != null) {
            authorizationService.checkCanViewProject(task.getProject().getProjectId(), currentUserService.getCurrentUserId());
        }
        return toDetailResponse(task);
    }

    @Override
    @Transactional
    public TaskDetailResponse createTask(CreateTaskRequest request) {
        authorizationService.checkCanManageProject(request.getProjectId(), currentUserService.getCurrentUserId());
        Project project = projectRepository.findById(request.getProjectId())
                .orElseThrow(() -> new ResourceNotFoundException("Project not found"));

        if (request.getPlannedStartDate().isBefore(LocalDate.now())) {
            throw new BusinessException("plannedStartDate must not be earlier than today");
        }
        if (request.getPlannedEndDate().isBefore(request.getPlannedStartDate())) {
            throw new BusinessException("plannedEndDate must be on or after plannedStartDate");
        }

        Task task = new Task();
        task.setProject(project);
        task.setTaskName(request.getTaskName());
        task.setDescription(request.getDescription());
        task.setPriority(request.getPriority());
        task.setType(request.getType());
        task.setPlannedStartDate(request.getPlannedStartDate());
        task.setPlannedEndDate(request.getPlannedEndDate());
        task.setStatus("Pending");
        if (request.getAssigneeUserId() != null) {
            task.setAssignee(userRepository.findById(request.getAssigneeUserId())
                    .orElseThrow(() -> new ResourceNotFoundException("Assignee user not found")));
        }
        if (request.getSupervisorUserId() != null) {
            task.setSupervisor(userRepository.findById(request.getSupervisorUserId())
                    .orElseThrow(() -> new ResourceNotFoundException("Supervisor user not found")));
        }
        taskRepository.save(task);
        return toDetailResponse(task);
    }

    @Override
    @Transactional
    public TaskDetailResponse updateTask(Integer taskId, UpdateTaskRequest request) {
        Task task = taskRepository.findWithProjectByTaskId(taskId)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy Task với ID: " + taskId));
        Integer projectId = task.getProject() == null ? null : task.getProject().getProjectId();
        authorizationService.checkCanManageProject(projectId, currentUserService.getCurrentUserId());

        if (request.getPlannedStartDate() != null && request.getPlannedStartDate().isBefore(LocalDate.now())) {
            throw new BusinessException("plannedStartDate must not be earlier than today");
        }

        boolean alreadyAssigned = task.getAssignee() != null;
        if (alreadyAssigned && (request.getPlannedStartDate() != null || request.getPlannedEndDate() != null)) {
            throw new BusinessException("plannedStartDate/plannedEndDate can only be updated before the task is assigned");
        }

        if (request.getTaskName() != null) task.setTaskName(request.getTaskName());
        if (request.getDescription() != null) task.setDescription(request.getDescription());
        if (request.getPriority() != null) task.setPriority(request.getPriority());
        if (request.getType() != null) task.setType(request.getType());
        if (request.getStatus() != null) task.setStatus(request.getStatus());
        if (request.getPlannedStartDate() != null) task.setPlannedStartDate(request.getPlannedStartDate());
        if (request.getPlannedEndDate() != null) task.setPlannedEndDate(request.getPlannedEndDate());
        Integer oldAssigneeId = task.getAssignee() == null ? null : task.getAssignee().getUserId();
        if (Boolean.TRUE.equals(request.getClearAssignee())) {
            task.setAssignee(null);
        } else if (request.getAssigneeUserId() != null) {
            task.setAssignee(userRepository.findById(request.getAssigneeUserId())
                    .orElseThrow(() -> new ResourceNotFoundException("Assignee user not found")));
        }
        if (request.getAssigneeUserId() != null && !request.getAssigneeUserId().equals(oldAssigneeId)) {
            // Reassigning to a new person restarts the workflow.
            task.setStatus("Pending");
        }
        if (Boolean.TRUE.equals(request.getClearSupervisor())) {
            task.setSupervisor(null);
        } else if (request.getSupervisorUserId() != null) {
            task.setSupervisor(userRepository.findById(request.getSupervisorUserId())
                    .orElseThrow(() -> new ResourceNotFoundException("Supervisor user not found")));
        }

        if (task.getPlannedStartDate() != null && task.getPlannedEndDate() != null
                && task.getPlannedEndDate().isBefore(task.getPlannedStartDate())) {
            throw new BusinessException("plannedEndDate must be on or after plannedStartDate");
        }

        taskRepository.save(task);
        return toDetailResponse(task);
    }

    @Override
    @Transactional
    public void deleteTask(Integer taskId) {
        Task task = taskRepository.findWithProjectByTaskId(taskId)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy Task với ID: " + taskId));
        Integer projectId = task.getProject() == null ? null : task.getProject().getProjectId();
        authorizationService.checkCanManageProject(projectId, currentUserService.getCurrentUserId());

        taskCommentRepository.deleteAll(taskCommentRepository.findByTaskTaskId(taskId));
        taskRepository.delete(task);
    }

    @Override
    @Transactional
    public TaskDetailResponse updateStatus(Integer taskId, ChangeTaskStatusRequest request) {
        Task task = taskRepository.findWithProjectByTaskId(taskId)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy Task với ID: " + taskId));
        Integer currentUserId = currentUserService.getCurrentUserId();
        Integer projectId = task.getProject() == null ? null : task.getProject().getProjectId();
        boolean canManage = projectId != null && "Manager".equals(currentUserService.getCurrentUserRole())
                && authorizationService.isProjectOwner(projectId, currentUserId);
        boolean isAssignee = task.getAssignee() != null && task.getAssignee().getUserId().equals(currentUserId);
        if (!canManage && !isAssignee) {
            throw new ForbiddenException("You do not have permission to update this task's status");
        }

        String oldStatus = task.getStatus();
        String newStatus = request.getStatus();
        boolean startingWork = "Pending".equals(oldStatus) && "InProgress".equals(newStatus);
        boolean completingWork = "InProgress".equals(oldStatus) && "Done".equals(newStatus);
        if (!startingWork && !completingWork) {
            throw new BusinessException("Invalid status transition: " + oldStatus + " -> " + newStatus);
        }

        task.setStatus(newStatus);
        if (startingWork) task.setActualStartDate(LocalDate.now());
        if (completingWork) task.setActualEndDate(LocalDate.now());
        taskRepository.save(task);
        return toDetailResponse(task);
    }

    private TaskResponse toResponse(Task task) {
        TaskResponse r = new TaskResponse();
        r.taskId = task.getTaskId();
        r.taskName = task.getTaskName();
        r.description = task.getDescription();
        r.status = task.getStatus();
        r.priority = task.getPriority();
        r.type = task.getType();
        r.plannedStartDate = task.getPlannedStartDate();
        r.plannedEndDate = task.getPlannedEndDate();
        r.actualStartDate = task.getActualStartDate();
        r.actualEndDate = task.getActualEndDate();

        List<String> members = new ArrayList<>();
        User assignee = task.getAssignee();
        User supervisor = task.getSupervisor();
        if (assignee != null) members.add(assignee.getFullName() + " (" + assignee.getEmail() + ")");
        if (supervisor != null && (assignee == null || !supervisor.getUserId().equals(assignee.getUserId()))) {
            members.add(supervisor.getFullName() + " (" + supervisor.getEmail() + ")");
        }
        r.members = members;
        r.assigneeUserId = assignee == null ? null : assignee.getUserId();

        r.comments = taskCommentRepository.findByTaskTaskIdOrderByCreatedAtAsc(task.getTaskId())
                .stream().map(TaskComment::getContent).collect(Collectors.toList());

        User owner = task.getProject() == null ? null : task.getProject().getOwner();
        r.assignedByName = owner == null ? null : owner.getFullName();
        r.assignedByEmail = owner == null ? null : owner.getEmail();

        return r;
    }

    private TaskDetailResponse toDetailResponse(Task task) {
        TaskDetailResponse r = new TaskDetailResponse();
        r.taskId = task.getTaskId();
        r.taskName = task.getTaskName();
        r.description = task.getDescription();
        r.plannedStartDate = task.getPlannedStartDate();
        r.plannedEndDate = task.getPlannedEndDate();
        r.actualStartDate = task.getActualStartDate();
        r.actualEndDate = task.getActualEndDate();
        r.priority = task.getPriority();
        r.status = task.getStatus();
        r.type = task.getType();
        r.projectId = task.getProject() == null ? null : task.getProject().getProjectId();
        r.assignee = toUserSummary(task.getAssignee());
        r.supervisor = toUserSummary(task.getSupervisor());
        r.comments = taskCommentRepository.findByTaskTaskIdOrderByCreatedAtAsc(task.getTaskId())
                .stream().map(this::toCommentResponse).collect(Collectors.toList());
        return r;
    }

    private TaskCommentResponse toCommentResponse(TaskComment comment) {
        TaskCommentResponse r = new TaskCommentResponse();
        User user = comment.getUser();
        r.userId = user == null ? null : user.getUserId();
        r.userFullName = user == null ? null : user.getFullName();
        r.userEmail = user == null ? null : user.getEmail();
        r.userAvatarUrl = user == null ? null : user.getAvatarUrl();
        r.content = comment.getContent();
        r.createdAt = comment.getCreatedAt();
        return r;
    }

    private UserSummaryResponse toUserSummary(User user) {
        if (user == null) return null;
        UserSummaryResponse r = new UserSummaryResponse();
        r.userId = user.getUserId();
        r.email = user.getEmail();
        r.fullName = user.getFullName();
        r.phone = user.getPhone();
        r.avatarUrl = user.getAvatarUrl();
        r.role = user.getRole() == null ? null : user.getRole().getRoleName();
        r.isActive = user.getActive();
        return r;
    }
}

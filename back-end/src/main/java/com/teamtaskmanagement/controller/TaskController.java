package com.teamtaskmanagement.controller;

import com.teamtaskmanagement.dto.request.ChangeTaskStatusRequest;
import com.teamtaskmanagement.dto.request.CommentRequest;
import com.teamtaskmanagement.dto.request.CreateTaskRequest;
import com.teamtaskmanagement.dto.request.UpdateTaskRequest;
import com.teamtaskmanagement.dto.response.ApiResponse;
import com.teamtaskmanagement.dto.response.TaskDetailResponse;
import com.teamtaskmanagement.dto.response.TaskResponse;
import com.teamtaskmanagement.service.TaskService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/v1/tasks")
@CrossOrigin(origins = "*")
public class TaskController {

    private final TaskService taskService;

    // Constructor Injection thuần túy thay thế cho Lombok
    public TaskController(TaskService taskService) {
        this.taskService = taskService;
    }

    @GetMapping("/active")
    public ResponseEntity<List<TaskResponse>> getActiveTasks(@RequestParam String email) {
        List<TaskResponse> tasks = taskService.getActiveTasksByEmail(email);
        return ResponseEntity.ok(tasks);
    }

    @GetMapping("/requests")
    public ResponseEntity<List<TaskResponse>> getTaskRequests(@RequestParam String email) {
        List<TaskResponse> requests = taskService.getTaskRequestsByEmail(email);
        return ResponseEntity.ok(requests);
    }

    @PostMapping("/{taskId}/accept")
    public ResponseEntity<Void> acceptTask(@PathVariable Integer taskId) {
        taskService.acceptTask(taskId);
        return ResponseEntity.ok().build();
    }

    @PostMapping("/{taskId}/decline")
    public ResponseEntity<Void> declineTask(@PathVariable Integer taskId) {
        taskService.declineTask(taskId);
        return ResponseEntity.ok().build();
    }

    @PostMapping("/{taskId}/comments")
    public ResponseEntity<Void> addComment(
            @PathVariable Integer taskId,
            @RequestBody CommentRequest commentRequest) {
        taskService.addComment(taskId, commentRequest.getContent());
        return ResponseEntity.status(HttpStatus.CREATED).build();
    }

    @GetMapping
    public ApiResponse<List<TaskResponse>> getTasksByProject(@RequestParam Integer projectId) {
        return ApiResponse.ok("Success", taskService.getTasksByProject(projectId));
    }

    @GetMapping("/{taskId}")
    public ApiResponse<TaskDetailResponse> getTaskDetail(@PathVariable Integer taskId) {
        return ApiResponse.ok("Success", taskService.getTaskDetail(taskId));
    }

    @PostMapping
    public ApiResponse<TaskDetailResponse> createTask(@Valid @RequestBody CreateTaskRequest request) {
        return ApiResponse.ok("Task created", taskService.createTask(request));
    }

    @PutMapping("/{taskId}")
    public ApiResponse<TaskDetailResponse> updateTask(@PathVariable Integer taskId, @RequestBody UpdateTaskRequest request) {
        return ApiResponse.ok("Task updated", taskService.updateTask(taskId, request));
    }

    @DeleteMapping("/{taskId}")
    public ApiResponse<Void> deleteTask(@PathVariable Integer taskId) {
        taskService.deleteTask(taskId);
        return ApiResponse.ok("Task deleted", null);
    }

    @PatchMapping("/{taskId}/status")
    public ApiResponse<TaskDetailResponse> updateStatus(@PathVariable Integer taskId, @Valid @RequestBody ChangeTaskStatusRequest request) {
        return ApiResponse.ok("Status updated", taskService.updateStatus(taskId, request));
    }
}

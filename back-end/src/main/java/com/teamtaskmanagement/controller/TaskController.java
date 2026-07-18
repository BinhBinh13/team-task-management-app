package com.teamtaskmanagement.controller;

import com.teamtaskmanagement.dto.request.CommentRequest;
import com.teamtaskmanagement.dto.request.TaskTimeRequest;
import com.teamtaskmanagement.entity.Task;
import com.teamtaskmanagement.service.TaskService;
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
    public ResponseEntity<List<Task>> getActiveTasks(@RequestParam String email) {
        List<Task> tasks = taskService.getActiveTasksByEmail(email);
        return ResponseEntity.ok(tasks);
    }

    @GetMapping("/requests")
    public ResponseEntity<List<Task>> getTaskRequests(@RequestParam String email) {
        List<Task> requests = taskService.getTaskRequestsByEmail(email);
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

    @PutMapping("/{taskId}/time")
    public ResponseEntity<Void> updateTaskTime(
            @PathVariable Integer taskId, 
            @RequestBody TaskTimeRequest timeRequest) {
        taskService.updateTaskTime(taskId, timeRequest);
        return ResponseEntity.ok().build();
    }

    @PostMapping("/{taskId}/comments")
    public ResponseEntity<Void> addComment(
            @PathVariable Integer taskId, 
            @RequestBody CommentRequest commentRequest) {
        taskService.addComment(taskId, commentRequest.getContent());
        return ResponseEntity.status(HttpStatus.CREATED).build();
    }
}
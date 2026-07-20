package com.teamtaskmanagement.controller;

import com.teamtaskmanagement.dto.response.ApiResponse;
import com.teamtaskmanagement.dto.response.UserSummaryResponse;
import com.teamtaskmanagement.entity.User;
import com.teamtaskmanagement.exception.ResourceNotFoundException;
import com.teamtaskmanagement.repository.UserRepository;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/users")
public class UserController {
    private final UserRepository userRepository;

    public UserController(UserRepository userRepository) {
        this.userRepository = userRepository;
    }

    @GetMapping("/lookup")
    public ApiResponse<UserSummaryResponse> lookup(@RequestParam String email) {
        User user = userRepository.findByEmail(email)
                .orElseThrow(() -> new ResourceNotFoundException("User not found"));
        UserSummaryResponse r = new UserSummaryResponse();
        r.userId = user.getUserId();
        r.email = user.getEmail();
        r.fullName = user.getFullName();
        r.phone = user.getPhone();
        r.avatarUrl = user.getAvatarUrl();
        r.role = user.getRole() == null ? null : user.getRole().getRoleName();
        r.isActive = user.getActive();
        return ApiResponse.ok("Success", r);
    }
}

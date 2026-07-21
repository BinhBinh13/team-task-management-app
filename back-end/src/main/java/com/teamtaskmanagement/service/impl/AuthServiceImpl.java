package com.teamtaskmanagement.service.impl;

import com.teamtaskmanagement.dto.request.ForgotPasswordRequest;
import com.teamtaskmanagement.dto.request.LoginRequest;
import com.teamtaskmanagement.dto.request.LogoutRequest;
import com.teamtaskmanagement.dto.request.RegisterRequest;
import com.teamtaskmanagement.dto.response.LoginResponse;
import com.teamtaskmanagement.dto.response.UserProfileResponse;
import com.teamtaskmanagement.entity.RefreshToken;
import com.teamtaskmanagement.entity.Role;
import com.teamtaskmanagement.entity.User;
import com.teamtaskmanagement.exception.BusinessException;
import com.teamtaskmanagement.exception.DuplicateResourceException;
import com.teamtaskmanagement.exception.ResourceNotFoundException;
import com.teamtaskmanagement.exception.UnauthorizedException;
import com.teamtaskmanagement.mapper.UserMapper;
import com.teamtaskmanagement.repository.RefreshTokenRepository;
import com.teamtaskmanagement.repository.RoleRepository;
import com.teamtaskmanagement.repository.UserRepository;
import com.teamtaskmanagement.security.jwt.JwtTokenProvider;
import com.teamtaskmanagement.security.service.CustomUserPrincipal;
import com.teamtaskmanagement.service.AuthService;
import com.teamtaskmanagement.service.CurrentUserService;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.security.authentication.BadCredentialsException;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.time.LocalDateTime;
import java.util.UUID;

@Service
public class AuthServiceImpl implements AuthService {
    private static final java.util.Set<String> ALLOWED_REGISTRATION_ROLES = java.util.Set.of("Manager", "TeamMember");

    private final UserRepository userRepository;
    private final RoleRepository roleRepository;
    private final RefreshTokenRepository refreshTokenRepository;
    private final PasswordEncoder passwordEncoder;
    private final JwtTokenProvider jwtTokenProvider;
    private final CurrentUserService currentUserService;
    private final long refreshExpiration;

    public AuthServiceImpl(UserRepository userRepository, RoleRepository roleRepository,
                           RefreshTokenRepository refreshTokenRepository,
                           PasswordEncoder passwordEncoder, JwtTokenProvider jwtTokenProvider,
                           CurrentUserService currentUserService,
                           @Value("${jwt.refresh-token-expiration}") long refreshExpiration) {
        this.userRepository = userRepository;
        this.roleRepository = roleRepository;
        this.refreshTokenRepository = refreshTokenRepository;
        this.passwordEncoder = passwordEncoder;
        this.jwtTokenProvider = jwtTokenProvider;
        this.currentUserService = currentUserService;
        this.refreshExpiration = refreshExpiration;
    }

    @Transactional
    public LoginResponse login(LoginRequest request) {
        User user = userRepository.findByEmail(request.getEmail())
                .orElseThrow(() -> new BadCredentialsException("Invalid email or password"));
        if (!Boolean.TRUE.equals(user.getActive()) || !passwordEncoder.matches(request.getPassword(), user.getPasswordHash())) {
            throw new BadCredentialsException("Invalid email or password");
        }
        return issueTokens(user);
    }

    @Transactional
    public LoginResponse register(RegisterRequest request) {
        if (userRepository.findByEmail(request.getEmail()).isPresent()) {
            throw new DuplicateResourceException("Email is already registered");
        }
        if (!ALLOWED_REGISTRATION_ROLES.contains(request.getRole())) {
            throw new BusinessException("Role must be either 'Manager' or 'TeamMember'");
        }
        Role role = roleRepository.findByRoleName(request.getRole())
                .orElseThrow(() -> new ResourceNotFoundException("Role not found: " + request.getRole()));

        User user = new User();
        user.setEmail(request.getEmail());
        user.setPasswordHash(passwordEncoder.encode(request.getPassword()));
        user.setFullName(request.getFullName());
        user.setPhone(request.getPhone());
        user.setActive(true);
        user.setRole(role);
        userRepository.save(user);

        return issueTokens(user);
    }

    public UserProfileResponse me() {
        User user = userRepository.findByEmail(currentUserService.getCurrentUserEmail())
                .orElseThrow(() -> new UnauthorizedException("Unauthorized"));
        return UserMapper.toProfile(user);
    }

    @Transactional
    public void logout(LogoutRequest request) {
        Integer currentUserId = currentUserService.getCurrentUserId();
        RefreshToken token = refreshTokenRepository.findByToken(request.getRefreshToken())
                .orElseThrow(() -> new UnauthorizedException("Invalid refresh token"));
        if (!token.getUser().getUserId().equals(currentUserId)) throw new UnauthorizedException("Invalid refresh token");
        token.setRevoked(true);
        token.setRevokedAt(LocalDateTime.now());
        refreshTokenRepository.save(token);
    }

    @Transactional
    public void forgotPassword(ForgotPasswordRequest request) {
        User user = userRepository.findByEmail(request.getEmail())
                .orElseThrow(() -> new ResourceNotFoundException("No account found with this email"));
        user.setPasswordHash(passwordEncoder.encode(request.getNewPassword()));
        userRepository.save(user);
    }

    private LoginResponse issueTokens(User user) {
        String access = jwtTokenProvider.generateAccessToken(new CustomUserPrincipal(user));
        RefreshToken refresh = new RefreshToken();
        refresh.setUser(user);
        refresh.setToken(UUID.randomUUID().toString() + UUID.randomUUID());
        refresh.setCreatedAt(LocalDateTime.now());
        refresh.setExpiresAt(LocalDateTime.now().plusNanos(refreshExpiration * 1_000_000));
        refresh.setRevoked(false);
        refreshTokenRepository.save(refresh);
        return new LoginResponse(access, refresh.getToken(), UserMapper.toProfile(user));
    }
}

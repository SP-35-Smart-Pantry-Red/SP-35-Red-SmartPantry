package com.smartpantry.backend.controller;

import com.smartpantry.backend.dto.RegisterRequest;
import com.smartpantry.backend.dto.RegisterResponse;
import com.smartpantry.backend.service.AuthService;

import jakarta.validation.Valid;

import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import com.smartpantry.backend.dto.LoginRequest;
import com.smartpantry.backend.dto.LoginResponse;

import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.jwt.Jwt;
import java.util.Map;

@RestController
@RequestMapping("/api/auth")
public class AuthController {

    private final AuthService authService;

    public AuthController(AuthService authService) {
        this.authService = authService;
    }

    @PostMapping("/register")
    public ResponseEntity<RegisterResponse> register(
            @Valid @RequestBody RegisterRequest request) {

        RegisterResponse response =
                authService.register(request);

        return ResponseEntity
                .status(HttpStatus.CREATED)
                .body(response);
    }
    @PostMapping("/login")
    public ResponseEntity<LoginResponse> login(
            @Valid @RequestBody LoginRequest request) {

        LoginResponse response =
              authService.login(request);

    	return ResponseEntity.ok(response);
    }

    @GetMapping("/me")
    public Map<String, Object> me(
            @AuthenticationPrincipal Jwt jwt) {

        return Map.of(
                     "userId", Integer.parseInt(jwt.getSubject()),
                     "message", "Successfully authenticated"
        );
    }
}

package com.smartpantry.backend.service;

import com.smartpantry.backend.dto.RegisterRequest;
import com.smartpantry.backend.dto.RegisterResponse;
import com.smartpantry.backend.repository.UserRepository;
import com.smartpantry.backend.repository.PantryRepository;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.web.server.ResponseStatusException;
import org.springframework.http.HttpStatus;
import org.springframework.dao.DuplicateKeyException;

import java.util.Locale;
import java.nio.charset.StandardCharsets;

import com.smartpantry.backend.dto.LoginRequest;
import com.smartpantry.backend.dto.LoginResponse;
import com.smartpantry.backend.model.User;

@Service
public class AuthService {

    private final UserRepository userRepository;
    private final PantryRepository pantryRepository;
    private final PasswordEncoder passwordEncoder;

    private final JwtService jwtService;

    public AuthService(
            UserRepository userRepository,
            PantryRepository pantryRepository,
            PasswordEncoder passwordEncoder,
            JwtService jwtService) {

        this.userRepository = userRepository;
        this.pantryRepository = pantryRepository;
        this.passwordEncoder = passwordEncoder;
	this.jwtService = jwtService;
    }

    @Transactional
    public RegisterResponse register(RegisterRequest request) {

        String email = request.email()
                .trim()
                .toLowerCase(Locale.ROOT);

        if (userRepository.existsByEmail(email)) {
            throw new ResponseStatusException(
                HttpStatus.CONFLICT,
                "Email is already registered"
            );
        }

        if (request.password()
                .getBytes(StandardCharsets.UTF_8).length > 72) {
            throw new ResponseStatusException(
                HttpStatus.BAD_REQUEST,
                "Password exceeds 72 bytes"
            );
        }

        String passwordHash =
                passwordEncoder.encode(request.password());

        int userId;

        try {
            userId = userRepository.createUser(
                request,
                passwordHash,
                email
            );
        } catch (DuplicateKeyException ex) {
            throw new ResponseStatusException(
                HttpStatus.CONFLICT,
                "Email is already registered"
            );
        }

        int pantryId =
                pantryRepository.createPantry(userId);

        return new RegisterResponse(
            userId,
            pantryId,
            email,
            "Registration successful"
        );
    }
public LoginResponse login(LoginRequest request) {

    String email = request.email()
            .trim()
            .toLowerCase(Locale.ROOT);

    if (request.password()
            .getBytes(StandardCharsets.UTF_8).length > 72) {
        throw new ResponseStatusException(
            HttpStatus.UNAUTHORIZED,
            "Invalid email or password"
        );
    }

    User user = userRepository.findByEmail(email)
            .orElseThrow(() ->
                new ResponseStatusException(
                    HttpStatus.UNAUTHORIZED,
                    "Invalid email or password"
                )
            );

    if (!passwordEncoder.matches(
            request.password(),
            user.passwordHash())) {

        throw new ResponseStatusException(
            HttpStatus.UNAUTHORIZED,
            "Invalid email or password"
        );
    }

    String token = jwtService.generateToken(user);

    return new LoginResponse(
        user.userId(),
        user.pantryId(),
        user.email(),
        "Login successful",
	token
    );
}
}

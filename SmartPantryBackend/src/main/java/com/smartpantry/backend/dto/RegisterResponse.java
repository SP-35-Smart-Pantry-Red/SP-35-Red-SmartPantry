package com.smartpantry.backend.dto;

public record RegisterResponse(
    int userId,
    int pantryId,
    String email,
    String message
) {}

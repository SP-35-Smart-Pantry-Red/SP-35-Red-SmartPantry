package com.smartpantry.backend.dto;

public record LoginResponse(
    int userId,
    int pantryId,
    String email,
    String message,
    String token
) {}

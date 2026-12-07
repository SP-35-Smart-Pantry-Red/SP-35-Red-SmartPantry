package com.smartpantry.backend.model;

public record User(
    int userId,
    int pantryId,
    String email,
    String passwordHash
) {}

package com.smartpantry.backend.dto;

import java.time.LocalDate;

import jakarta.validation.constraints.*;

public record RegisterRequest(

    @NotBlank
    @Size(max = 50)
    String firstName,

    @Size(max = 50)
    String middleName,

    @NotBlank
    @Size(max = 50)
    String lastName,

    @Past
    LocalDate dob,

    @NotBlank
    @Size(max = 255)
    @Email
    String email,

    @Size(max = 20)
    String phoneNumber,

    @NotBlank
    @Size(min = 8, max = 72)
    String password

) {}

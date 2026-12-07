package com.smartpantry.backend.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public record GroceryItemRequest(

    @NotBlank
    @Size(max = 255)
    String foodName,

    @NotBlank
    @Size(max = 50)
    String quantity

) {}

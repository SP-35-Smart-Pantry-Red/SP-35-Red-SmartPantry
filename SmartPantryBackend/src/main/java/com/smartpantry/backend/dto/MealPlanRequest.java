package com.smartpantry.backend.dto;

import java.time.LocalDate;
import jakarta.validation.constraints.*;

public record MealPlanRequest(

    @Positive
    int spoonacularId,

    @NotBlank
    @Size(max = 255)
    String recipeName,

    @NotNull
    LocalDate mealDate,

    @NotBlank
    @Pattern(regexp = "Breakfast|Lunch|Dinner|Snack")
    String mealType

) {}

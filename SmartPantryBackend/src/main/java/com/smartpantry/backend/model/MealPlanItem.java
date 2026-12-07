package com.smartpantry.backend.model;

import java.time.LocalDate;

public record MealPlanItem(
    int planItemId,
    int planId,
    int recipeId,
    int spoonacularId,
    String recipeName,
    LocalDate mealDate,
    String mealType
) {}

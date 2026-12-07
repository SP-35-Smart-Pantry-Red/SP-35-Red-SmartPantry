package com.smartpantry.backend.controller;

import com.smartpantry.backend.dto.MealPlanRequest;
import com.smartpantry.backend.model.MealPlanItem;
import com.smartpantry.backend.repository.MealPlanRepository;

import jakarta.validation.Valid;
import jakarta.validation.constraints.*;

import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

import java.time.LocalDate;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/meal-plans")
public class MealPlanController {

    private final MealPlanRepository repository;

    public MealPlanController(
            MealPlanRepository repository) {

        this.repository = repository;
    }

    // Retrieve scheduled meals
    @GetMapping
    public List<MealPlanItem> getMeals(
            @AuthenticationPrincipal Jwt jwt) {

        int userId = Integer.parseInt(jwt.getSubject());

        return repository.findByUserId(userId);
    }

    // Schedule a recipe
    @PostMapping("/items")
    public ResponseEntity<Map<String, Object>> addMeal(
            @AuthenticationPrincipal Jwt jwt,
            @Valid @RequestBody MealPlanRequest request) {

        int userId = Integer.parseInt(jwt.getSubject());

        int planItemId = repository.addMeal(
            userId,
            request
        );

        return ResponseEntity
            .status(HttpStatus.CREATED)
            .body(Map.of(
                "planItemId", planItemId,
                "message", "Meal scheduled successfully"
            ));
    }

    // Request object for rescheduling
    public record RescheduleRequest(

        @NotNull
        LocalDate mealDate,

        @NotBlank
        @Pattern(regexp = "Breakfast|Lunch|Dinner|Snack")
        String mealType

    ) {}

    // Reschedule an existing meal
    @PutMapping("/items/{id}")
    public Map<String, Object> updateMeal(
            @AuthenticationPrincipal Jwt jwt,
            @PathVariable int id,
            @Valid @RequestBody RescheduleRequest request) {

        int userId = Integer.parseInt(jwt.getSubject());

        int rows = repository.updateMeal(
            userId,
            id,
            request.mealDate(),
            request.mealType()
        );

        if (rows == 0) {
            throw new ResponseStatusException(
                HttpStatus.NOT_FOUND,
                "Meal not found"
            );
        }

        return Map.of(
            "message", "Meal updated successfully"
        );
    }

    // Delete a scheduled meal
    @DeleteMapping("/items/{id}")
    public ResponseEntity<Void> deleteMeal(
            @AuthenticationPrincipal Jwt jwt,
            @PathVariable int id) {

        int userId = Integer.parseInt(jwt.getSubject());

        int rows = repository.deleteMeal(userId, id);

        if (rows == 0) {
            throw new ResponseStatusException(
                HttpStatus.NOT_FOUND,
                "Meal not found"
            );
        }

        return ResponseEntity.noContent().build();
    }
}

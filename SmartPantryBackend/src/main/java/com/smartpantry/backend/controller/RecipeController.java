package com.smartpantry.backend.controller;

import com.smartpantry.backend.service.RecipeService;

import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/recipes")
public class RecipeController {

    private final RecipeService recipeService;

    public RecipeController(RecipeService recipeService) {
        this.recipeService = recipeService;
    }

    @GetMapping("/search")
    public Object searchRecipes(
            @RequestParam String query) {

        return recipeService.searchRecipes(query);
    }

    @GetMapping("/by-pantry")
    public Object findByPantry(
            @AuthenticationPrincipal Jwt jwt) {

        int userId = Integer.parseInt(jwt.getSubject());

        return recipeService.findByPantry(userId);
    }

    @GetMapping("/{id}")
    public Object getRecipe(@PathVariable int id) {

        return recipeService.getRecipe(id);
    }
}

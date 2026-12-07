package com.smartpantry.backend.service;

import com.smartpantry.backend.repository.PantryItemRepository;
import com.smartpantry.backend.model.PantryItem;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.web.client.RestClient;
import org.springframework.web.client.RestClientException;
import org.springframework.web.client.HttpClientErrorException;
import org.springframework.web.server.ResponseStatusException;
import org.springframework.http.HttpStatus;
import org.springframework.http.client.JdkClientHttpRequestFactory;

import java.net.http.HttpClient;
import java.time.Duration;
import java.time.LocalDate;
import java.util.Map;
import java.util.List;
import java.util.stream.Collectors;

@Service
public class RecipeService {

    private final RestClient restClient;
    private final PantryItemRepository pantryRepository;

    public RecipeService(
            PantryItemRepository pantryRepository,
            @Value("${spoonacular.api.key}") String apiKey) {

        this.pantryRepository = pantryRepository;

        HttpClient client = HttpClient.newBuilder()
            .connectTimeout(Duration.ofSeconds(5))
            .build();

        JdkClientHttpRequestFactory factory =
            new JdkClientHttpRequestFactory(client);

        factory.setReadTimeout(Duration.ofSeconds(15));

        this.restClient = RestClient.builder()
            .baseUrl("https://api.spoonacular.com")
            .requestFactory(factory)
            .defaultHeader("x-api-key", apiKey)
            .build();
    }

    // Search recipes by name
    public Object searchRecipes(String query) {

        if (query.isBlank() || query.length() > 100) {
            throw new ResponseStatusException(
                HttpStatus.BAD_REQUEST,
                "Invalid recipe search"
            );
        }

        try {
            return restClient.get()
                .uri(uriBuilder -> uriBuilder
                    .path("/recipes/complexSearch")
                    .queryParam("query", query)
                    .queryParam("number", 10)
                    .build())
                .retrieve()
                .body(Map.class);

        } catch (RestClientException ex) {
            throw new ResponseStatusException(
                HttpStatus.BAD_GATEWAY,
                "Recipe search unavailable"
            );
        }
    }

    // Find recipes using pantry ingredients
    public Object findByPantry(int userId) {

        String ingredients = pantryRepository
            .findByUserId(userId)
            .stream()
            .filter(item -> item.quantity().signum() > 0)
            .filter(item ->
                item.expirationDate() == null ||
                !item.expirationDate().isBefore(
                    LocalDate.now()
                )
            )
            .map(PantryItem::foodName)
            .distinct()
            .limit(20)
            .collect(Collectors.joining(","));

        if (ingredients.isBlank()) {
            return List.of();
        }

        try {
            return restClient.get()
                .uri(uriBuilder -> uriBuilder
                    .path("/recipes/findByIngredients")
                    .queryParam("ingredients", ingredients)
                    .queryParam("number", 10)
                    .queryParam("ranking", 2)
                    .queryParam("ignorePantry", false)
                    .build())
                .retrieve()
                .body(List.class);

        } catch (RestClientException ex) {
            throw new ResponseStatusException(
                HttpStatus.BAD_GATEWAY,
                "Recipe recommendations unavailable"
            );
        }
    }

    // Retrieve individual recipe details
    public Object getRecipe(int recipeId) {

        if (recipeId <= 0) {
            throw new ResponseStatusException(
                HttpStatus.BAD_REQUEST,
                "Invalid recipe ID"
            );
        }

        try {
            return restClient.get()
                .uri(uriBuilder -> uriBuilder
                    .path("/recipes/{id}/information")
                    .queryParam("includeNutrition", false)
                    .build(recipeId))
                .retrieve()
                .body(Map.class);

        } catch (HttpClientErrorException.NotFound ex) {
            throw new ResponseStatusException(
                HttpStatus.NOT_FOUND,
                "Recipe not found"
            );

        } catch (RestClientException ex) {
            throw new ResponseStatusException(
                HttpStatus.BAD_GATEWAY,
                "Recipe details unavailable"
            );
        }
    }
}

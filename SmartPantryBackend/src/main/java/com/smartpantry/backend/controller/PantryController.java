package com.smartpantry.backend.controller;

import com.smartpantry.backend.model.PantryItem;
import com.smartpantry.backend.dto.PantryItemRequest;
import com.smartpantry.backend.repository.PantryItemRepository;

import jakarta.validation.Valid;

import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/pantry")
public class PantryController {

    private final PantryItemRepository repository;

    public PantryController(
            PantryItemRepository repository) {

        this.repository = repository;
    }

    // Retrieve inventory
    @GetMapping
    public List<PantryItem> getPantry(
            @AuthenticationPrincipal Jwt jwt) {

        int userId = Integer.parseInt(jwt.getSubject());

        return repository.findByUserId(userId);
    }

    // Add item
    @PostMapping("/items")
    public ResponseEntity<Map<String, Object>> addItem(
            @AuthenticationPrincipal Jwt jwt,
            @Valid @RequestBody PantryItemRequest request) {

        int userId = Integer.parseInt(jwt.getSubject());

        validateProduct(request);

        Integer itemId = repository.addItem(
            userId,
            request
        );

        if (itemId == null) {
            throw new ResponseStatusException(
                HttpStatus.NOT_FOUND,
                "Pantry not found"
            );
        }

        return ResponseEntity
            .status(HttpStatus.CREATED)
            .body(Map.of(
                "itemId", itemId,
                "message", "Item added successfully"
            ));
    }

    // Update item
    @PutMapping("/items/{id}")
    public Map<String, Object> updateItem(
            @AuthenticationPrincipal Jwt jwt,
            @PathVariable int id,
            @Valid @RequestBody PantryItemRequest request) {

        int userId = Integer.parseInt(jwt.getSubject());

        validateProduct(request);

        int rows = repository.updateItem(
            userId,
            id,
            request
        );

        if (rows == 0) {
            throw new ResponseStatusException(
                HttpStatus.NOT_FOUND,
                "Item not found"
            );
        }

        return Map.of(
            "message", "Item updated successfully"
        );
    }

    // Delete item
    @DeleteMapping("/items/{id}")
    public ResponseEntity<Void> deleteItem(
            @AuthenticationPrincipal Jwt jwt,
            @PathVariable int id) {

        int userId = Integer.parseInt(jwt.getSubject());

        int rows = repository.deleteItem(userId, id);

        if (rows == 0) {
            throw new ResponseStatusException(
                HttpStatus.NOT_FOUND,
                "Item not found"
            );
        }

        return ResponseEntity.noContent().build();
    }

    private void validateProduct(
            PantryItemRequest request) {

        if (request.productId() != null &&
            !repository.productExists(request.productId())) {

            throw new ResponseStatusException(
                HttpStatus.BAD_REQUEST,
                "Invalid product ID"
            );
        }
    }
}

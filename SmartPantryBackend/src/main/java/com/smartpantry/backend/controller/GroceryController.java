
package com.smartpantry.backend.controller;

import com.smartpantry.backend.model.GroceryItem;
import com.smartpantry.backend.dto.GroceryItemRequest;
import com.smartpantry.backend.dto.GroceryItemUpdateRequest;
import com.smartpantry.backend.service.GroceryService;

import jakarta.validation.Valid;

import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/grocery")
public class GroceryController {

    private final GroceryService groceryService;

    public GroceryController(GroceryService groceryService) {

        this.groceryService = groceryService;
    }

    // Retrieve grocery list
    @GetMapping
    public List<GroceryItem> getItems(
            @AuthenticationPrincipal Jwt jwt) {

        int userId = Integer.parseInt(jwt.getSubject());

        return groceryService.getItems(userId);
    }

    // Add grocery item
    @PostMapping("/items")
    public ResponseEntity<?> addItem(
            @AuthenticationPrincipal Jwt jwt,
            @Valid @RequestBody GroceryItemRequest request) {

        int userId = Integer.parseInt(jwt.getSubject());

        int itemId = groceryService.addItem(
            userId,
            request
        );

        return ResponseEntity
            .status(HttpStatus.CREATED)
            .body(Map.of(
                "itemId", itemId,
                "message", "Grocery item added"
            ));
    }

    // Update completion status
    @PutMapping("/items/{id}")
    public ResponseEntity<Void> setDone(
            @AuthenticationPrincipal Jwt jwt,
            @PathVariable int id,
            @Valid @RequestBody GroceryItemUpdateRequest request) {

        int userId = Integer.parseInt(jwt.getSubject());

        groceryService.setDone(
            userId,
            id,
            request.done()
        );

        return ResponseEntity.noContent().build();
    }

    // Delete individual item
    @DeleteMapping("/items/{id}")
    public ResponseEntity<Void> deleteItem(
            @AuthenticationPrincipal Jwt jwt,
            @PathVariable int id) {

        int userId = Integer.parseInt(jwt.getSubject());

        groceryService.deleteItem(userId, id);

        return ResponseEntity.noContent().build();
    }

    // Clear completed items
    @DeleteMapping("/completed")
    public ResponseEntity<Void> clearCompleted(
            @AuthenticationPrincipal Jwt jwt) {

        int userId = Integer.parseInt(jwt.getSubject());

        groceryService.clearCompleted(userId);

        return ResponseEntity.noContent().build();
    }

    // Clear entire grocery list
    @DeleteMapping("/all")
    public ResponseEntity<Void> clearAll(
            @AuthenticationPrincipal Jwt jwt) {

        int userId = Integer.parseInt(jwt.getSubject());

        groceryService.clearAll(userId);

        return ResponseEntity.noContent().build();
    }
}

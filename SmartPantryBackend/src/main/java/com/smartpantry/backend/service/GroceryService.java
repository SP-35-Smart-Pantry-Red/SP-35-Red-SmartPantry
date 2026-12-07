
package com.smartpantry.backend.service;

import com.smartpantry.backend.model.GroceryItem;
import com.smartpantry.backend.dto.GroceryItemRequest;
import com.smartpantry.backend.repository.GroceryItemRepository;

import org.springframework.stereotype.Service;
import org.springframework.dao.DuplicateKeyException;
import org.springframework.http.HttpStatus;
import org.springframework.web.server.ResponseStatusException;

import java.util.List;

@Service
public class GroceryService {

    private final GroceryItemRepository groceryRepository;

    public GroceryService(
            GroceryItemRepository groceryRepository) {

        this.groceryRepository = groceryRepository;
    }

    public List<GroceryItem> getItems(int userId) {

        return groceryRepository.findByUserId(userId);
    }

    public int addItem(
            int userId,
            GroceryItemRequest request) {

        if (groceryRepository.itemExists(
                userId,
                request.foodName())) {

            throw new ResponseStatusException(
                HttpStatus.CONFLICT,
                "Item already exists in grocery list"
            );
        }

        try {
            return groceryRepository.addItem(
                userId,
                request
            );

        } catch (DuplicateKeyException ex) {

            throw new ResponseStatusException(
                HttpStatus.CONFLICT,
                "Item already exists in grocery list"
            );
        }
    }

    public void setDone(
            int userId,
            int itemId,
            boolean done) {

        int updated = groceryRepository.setDone(
            userId,
            itemId,
            done
        );

        if (updated == 0) {
            throw new ResponseStatusException(
                HttpStatus.NOT_FOUND,
                "Grocery item not found"
            );
        }
    }

    public void deleteItem(int userId, int itemId) {

        int deleted = groceryRepository.deleteItem(
            userId,
            itemId
        );

        if (deleted == 0) {
            throw new ResponseStatusException(
                HttpStatus.NOT_FOUND,
                "Grocery item not found"
            );
        }
    }

    public void clearCompleted(int userId) {

        groceryRepository.clearCompleted(userId);
    }

    public void clearAll(int userId) {

        groceryRepository.clearAll(userId);
    }
}

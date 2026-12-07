package com.smartpantry.backend.model;

public record GroceryItem(
    int itemId,
    String foodName,
    String quantity,
    boolean done
) {}

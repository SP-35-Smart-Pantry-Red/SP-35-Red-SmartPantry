package com.smartpantry.backend.model;

public record FoodProduct(
    int productId,
    String barcode,
    String productName,
    String category
) {}

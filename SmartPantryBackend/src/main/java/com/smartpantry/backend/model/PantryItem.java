package com.smartpantry.backend.model;

import java.math.BigDecimal;
import java.time.LocalDate;

public record PantryItem(
    int itemId,
    Integer productId,
    String foodName,
    BigDecimal quantity,
    String unit,
    LocalDate expirationDate,
    String barcode,
    String category
) {}

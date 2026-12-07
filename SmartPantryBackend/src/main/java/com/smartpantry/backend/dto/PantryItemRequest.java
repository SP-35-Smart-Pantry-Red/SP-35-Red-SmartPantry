package com.smartpantry.backend.dto;

import java.math.BigDecimal;
import java.time.LocalDate;
import jakarta.validation.constraints.*;

public record PantryItemRequest(

    @Positive
    Integer productId,

    @NotBlank
    @Size(max = 255)
    String foodName,

    @NotNull
    @DecimalMin("0.00")
    @Digits(integer = 8, fraction = 2)
    BigDecimal quantity,

    @NotBlank
    @Size(max = 10)
    String unit,

    LocalDate expirationDate

) {}

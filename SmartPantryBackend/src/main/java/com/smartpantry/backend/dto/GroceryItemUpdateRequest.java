package com.smartpantry.backend.dto;

import jakarta.validation.constraints.NotNull;

public record GroceryItemUpdateRequest(

    @NotNull
    Boolean done

) {}

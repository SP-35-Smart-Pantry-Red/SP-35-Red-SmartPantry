package com.smartpantry.backend.controller;

import com.smartpantry.backend.model.FoodProduct;
import com.smartpantry.backend.service.ProductService;

import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/products")
public class ProductController {

    private final ProductService productService;

    public ProductController(ProductService productService) {
        this.productService = productService;
    }

    @GetMapping("/{barcode}")
    public FoodProduct getProduct(
            @PathVariable String barcode) {

        return productService.findProduct(barcode);
    }
}

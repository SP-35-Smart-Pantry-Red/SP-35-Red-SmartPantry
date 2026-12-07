package com.smartpantry.backend.repository;

import com.smartpantry.backend.model.FoodProduct;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.util.Optional;

@Repository
public class FoodProductRepository {

    private final JdbcTemplate jdbcTemplate;

    public FoodProductRepository(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    public Optional<FoodProduct> findByBarcode(String barcode) {

        String sql = """
            SELECT Product_ID, Barcode, Product_Name, Category
            FROM dbo.FOOD_PRODUCTS
            WHERE Barcode = ?
            """;

        return jdbcTemplate.query(
            sql,
            (rs, rowNum) -> new FoodProduct(
                rs.getInt("Product_ID"),
                rs.getString("Barcode"),
                rs.getString("Product_Name"),
                rs.getString("Category")
            ),
            barcode
        ).stream().findFirst();
    }

    public FoodProduct save(
            String barcode,
            String productName,
            String category) {

        String sql = """
            INSERT INTO dbo.FOOD_PRODUCTS (
                Barcode,
                Product_Name,
                Category
            )
            OUTPUT INSERTED.Product_ID
            VALUES (?, ?, ?)
            """;

        Integer productId = jdbcTemplate.queryForObject(
            sql,
            Integer.class,
            barcode,
            productName,
            category
        );

        return new FoodProduct(
            productId,
            barcode,
            productName,
            category
        );
    }
}

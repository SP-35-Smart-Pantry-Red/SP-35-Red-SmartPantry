package com.smartpantry.backend.repository;

import com.smartpantry.backend.model.PantryItem;
import com.smartpantry.backend.dto.PantryItemRequest;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.time.LocalDate;
import java.util.List;

@Repository
public class PantryItemRepository {

    private final JdbcTemplate jdbcTemplate;

    public PantryItemRepository(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    // Retrieve inventory
    public List<PantryItem> findByUserId(int userId) {

        String sql = """
            SELECT
                pi.Item_ID,
                pi.Product_ID,
                pi.Food_Name,
                pi.Quantity,
                pi.Unit,
                pi.Expiration_Date,
                fp.Barcode,
                fp.Category
            FROM dbo.PANTRY_ITEMS pi
            INNER JOIN dbo.USER_PANTRY up
                ON pi.Pantry_ID = up.Pantry_ID
            LEFT JOIN dbo.FOOD_PRODUCTS fp
                ON pi.Product_ID = fp.Product_ID
            WHERE up.User_ID = ?
            ORDER BY pi.Expiration_Date, pi.Food_Name
            """;

        return jdbcTemplate.query(
            sql,
            (rs, rowNum) -> new PantryItem(
                rs.getInt("Item_ID"),
                rs.getObject("Product_ID", Integer.class),
                rs.getString("Food_Name"),
                rs.getBigDecimal("Quantity"),
                rs.getString("Unit"),
                rs.getObject(
                    "Expiration_Date",
                    LocalDate.class
                ),
                rs.getString("Barcode"),
                rs.getString("Category")
            ),
            userId
        );
    }

    // Add inventory item
    public Integer addItem(
            int userId,
            PantryItemRequest request) {

        String sql = """
            INSERT INTO dbo.PANTRY_ITEMS (
                Pantry_ID,
                Product_ID,
                Food_Name,
                Quantity,
                Unit,
                Expiration_Date
            )
            OUTPUT INSERTED.Item_ID
            SELECT Pantry_ID, ?, ?, ?, ?, ?
            FROM dbo.USER_PANTRY
            WHERE User_ID = ?
            """;

        List<Integer> ids = jdbcTemplate.query(
            sql,
            (rs, rowNum) -> rs.getInt(1),
            request.productId(),
            request.foodName(),
            request.quantity(),
            request.unit(),
            request.expirationDate(),
            userId
        );

        return ids.isEmpty() ? null : ids.getFirst();
    }

    // Update inventory item
    public int updateItem(
            int userId,
            int itemId,
            PantryItemRequest request) {

        String sql = """
            UPDATE pi
            SET Product_ID = ?,
                Food_Name = ?,
                Quantity = ?,
                Unit = ?,
                Expiration_Date = ?
            FROM dbo.PANTRY_ITEMS pi
            INNER JOIN dbo.USER_PANTRY up
                ON pi.Pantry_ID = up.Pantry_ID
            WHERE pi.Item_ID = ?
                AND up.User_ID = ?
            """;

        return jdbcTemplate.update(
            sql,
            request.productId(),
            request.foodName(),
            request.quantity(),
            request.unit(),
            request.expirationDate(),
            itemId,
            userId
        );
    }

    // Delete inventory item
    public int deleteItem(int userId, int itemId) {

        String sql = """
            DELETE pi
            FROM dbo.PANTRY_ITEMS pi
            INNER JOIN dbo.USER_PANTRY up
                ON pi.Pantry_ID = up.Pantry_ID
            WHERE pi.Item_ID = ?
                AND up.User_ID = ?
            """;

        return jdbcTemplate.update(
            sql,
            itemId,
            userId
        );
    }

    // Validate optional product association
    public boolean productExists(int productId) {

        Integer count = jdbcTemplate.queryForObject(
            """
            SELECT COUNT(*)
            FROM dbo.FOOD_PRODUCTS
            WHERE Product_ID = ?
            """,
            Integer.class,
            productId
        );

        return count != null && count > 0;
    }
}

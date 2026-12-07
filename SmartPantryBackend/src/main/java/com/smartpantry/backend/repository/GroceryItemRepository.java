
package com.smartpantry.backend.repository;

import com.smartpantry.backend.model.GroceryItem;
import com.smartpantry.backend.dto.GroceryItemRequest;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public class GroceryItemRepository {

    private final JdbcTemplate jdbcTemplate;

    public GroceryItemRepository(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    // Retrieve user's grocery list
    public List<GroceryItem> findByUserId(int userId) {

        String sql = """
            SELECT
                Grocery_Item_ID,
                Food_Name,
                Quantity,
                Is_Completed
            FROM dbo.GROCERY_LIST_ITEMS
            WHERE User_ID = ?
            ORDER BY Is_Completed, Created_At, Grocery_Item_ID
            """;

        return jdbcTemplate.query(
            sql,
            (rs, rowNum) -> new GroceryItem(
                rs.getInt("Grocery_Item_ID"),
                rs.getString("Food_Name"),
                rs.getString("Quantity"),
                rs.getBoolean("Is_Completed")
            ),
            userId
        );
    }

    // Add grocery item
    public int addItem(
            int userId,
            GroceryItemRequest request) {

        String sql = """
            INSERT INTO dbo.GROCERY_LIST_ITEMS (
                User_ID,
                Food_Name,
                Quantity
            )
            OUTPUT INSERTED.Grocery_Item_ID
            VALUES (?, ?, ?)
            """;

        return jdbcTemplate.queryForObject(
            sql,
            Integer.class,
            userId,
            request.foodName().trim(),
            request.quantity().trim()
        );
    }

    // Update completion status
    public int setDone(
            int userId,
            int itemId,
            boolean done) {

        String sql = """
            UPDATE dbo.GROCERY_LIST_ITEMS
            SET Is_Completed = ?
            WHERE Grocery_Item_ID = ?
                AND User_ID = ?
            """;

        return jdbcTemplate.update(
            sql,
            done,
            itemId,
            userId
        );
    }

    // Delete individual grocery item
    public int deleteItem(int userId, int itemId) {

        String sql = """
            DELETE FROM dbo.GROCERY_LIST_ITEMS
            WHERE Grocery_Item_ID = ?
                AND User_ID = ?
            """;

        return jdbcTemplate.update(
            sql,
            itemId,
            userId
        );
    }

    // Clear completed grocery items
    public int clearCompleted(int userId) {

        String sql = """
            DELETE FROM dbo.GROCERY_LIST_ITEMS
            WHERE User_ID = ?
                AND Is_Completed = 1
            """;

        return jdbcTemplate.update(sql, userId);
    }

    // Clear entire grocery list
    public int clearAll(int userId) {

        String sql = """
            DELETE FROM dbo.GROCERY_LIST_ITEMS
            WHERE User_ID = ?
            """;

        return jdbcTemplate.update(sql, userId);
    }

    // Prevent duplicate grocery items
    public boolean itemExists(int userId, String foodName) {

        String sql = """
            SELECT COUNT(*)
            FROM dbo.GROCERY_LIST_ITEMS
            WHERE User_ID = ?
                AND LOWER(Food_Name) = LOWER(?)
            """;

        Integer count = jdbcTemplate.queryForObject(
            sql,
            Integer.class,
            userId,
            foodName.trim()
        );

        return count != null && count > 0;
    }
}

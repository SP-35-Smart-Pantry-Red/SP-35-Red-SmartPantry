package com.smartpantry.backend.repository;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

@Repository
public class PantryRepository {

    private final JdbcTemplate jdbcTemplate;

    public PantryRepository(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    public int createPantry(int userId) {

        String sql = """
            INSERT INTO dbo.USER_PANTRY (User_ID)
            OUTPUT INSERTED.Pantry_ID
            VALUES (?)
            """;

        Integer pantryId = jdbcTemplate.queryForObject(
            sql,
            Integer.class,
            userId
        );

        if (pantryId == null) {
            throw new IllegalStateException(
                "Failed to retrieve generated pantry ID"
            );
        }

        return pantryId;
    }
}

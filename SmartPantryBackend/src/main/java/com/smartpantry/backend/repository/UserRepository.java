package com.smartpantry.backend.repository;

import com.smartpantry.backend.dto.RegisterRequest;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.Date;

import com.smartpantry.backend.model.User;
import java.util.Optional;

@Repository
public class UserRepository {

    private final JdbcTemplate jdbcTemplate;

    public UserRepository(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    public boolean existsByEmail(String email) {

        String sql = """
            SELECT COUNT(*)
            FROM dbo.USERS
            WHERE Email = ?
            """;

        Integer count = jdbcTemplate.queryForObject(
            sql,
            Integer.class,
            email
        );

        return count != null && count > 0;
    }

    public int createUser(
            RegisterRequest request,
            String passwordHash,
            String email) {

        String sql = """
            INSERT INTO dbo.USERS (
                First_Name,
                Middle_Name,
                Last_Name,
                DOB,
                Password_Hash,
                Phone_Number,
                Email
            )
            OUTPUT INSERTED.User_ID
            VALUES (?, ?, ?, ?, ?, ?, ?)
            """;

        Integer userId = jdbcTemplate.queryForObject(
            sql,
            Integer.class,
            request.firstName(),
            request.middleName(),
            request.lastName(),
            request.dob() != null ? Date.valueOf(request.dob()) : null,
            passwordHash,
            request.phoneNumber(),
            email
        );

        if (userId == null) {
            throw new IllegalStateException(
                "Failed to retrieve generated user ID"
            );
        }

        return userId;
    }

public Optional<User> findByEmail(String email) {

    String sql = """
        SELECT
            u.User_ID,
            p.Pantry_ID,
            u.Email,
            u.Password_Hash
        FROM dbo.USERS u
        INNER JOIN dbo.USER_PANTRY p
            ON u.User_ID = p.User_ID
        WHERE u.Email = ?
        """;

    return jdbcTemplate.query(
        sql,
        (rs, rowNum) -> new User(
            rs.getInt("User_ID"),
            rs.getInt("Pantry_ID"),
            rs.getString("Email"),
            rs.getString("Password_Hash")
        ),
        email
    ).stream().findFirst();
}
}

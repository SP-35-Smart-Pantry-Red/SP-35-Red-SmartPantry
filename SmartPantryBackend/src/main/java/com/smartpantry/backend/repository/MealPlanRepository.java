package com.smartpantry.backend.repository;

import com.smartpantry.backend.model.MealPlanItem;
import com.smartpantry.backend.dto.MealPlanRequest;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Transactional;

import java.sql.Date;
import java.time.LocalDate;
import java.util.List;

@Repository
public class MealPlanRepository {

    private final JdbcTemplate jdbcTemplate;

    public MealPlanRepository(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    // Retrieve all scheduled meals for a user
    public List<MealPlanItem> findByUserId(int userId) {

        String sql = """
            SELECT
                mpi.Plan_Item_ID,
                mp.Plan_ID,
                r.Recipe_ID,
                r.Spoonacular_ID,
                r.Recipe_Name,
                mpi.Meal_Date,
                mpi.Meal_Type
            FROM dbo.MEAL_PLANS mp
            INNER JOIN dbo.MEAL_PLAN_ITEMS mpi
                ON mp.Plan_ID = mpi.Plan_ID
            INNER JOIN dbo.RECIPES r
                ON mpi.Recipe_ID = r.Recipe_ID
            WHERE mp.User_ID = ?
            ORDER BY mpi.Meal_Date, mpi.Meal_Type
            """;

        return jdbcTemplate.query(
            sql,
            (rs, rowNum) -> new MealPlanItem(
                rs.getInt("Plan_Item_ID"),
                rs.getInt("Plan_ID"),
                rs.getInt("Recipe_ID"),
                rs.getInt("Spoonacular_ID"),
                rs.getString("Recipe_Name"),
                rs.getDate("Meal_Date").toLocalDate(),
                rs.getString("Meal_Type")
            ),
            userId
        );
    }

    // Schedule a meal
    @Transactional
    public int addMeal(
            int userId,
            MealPlanRequest request) {

        // Serialize meal plan creation for this user
        jdbcTemplate.queryForObject(
            """
            SELECT User_ID
            FROM dbo.USERS WITH (UPDLOCK, HOLDLOCK)
            WHERE User_ID = ?
            """,
            Integer.class,
            userId
        );

        int planId = getOrCreatePlan(userId);

        int recipeId = getOrCreateRecipe(
            request.spoonacularId(),
            request.recipeName()
        );

        return jdbcTemplate.queryForObject(
            """
            INSERT INTO dbo.MEAL_PLAN_ITEMS (
                Plan_ID,
                Recipe_ID,
                Meal_Date,
                Meal_Type
            )
            OUTPUT INSERTED.Plan_Item_ID
            VALUES (?, ?, ?, ?)
            """,
            Integer.class,
            planId,
            recipeId,
            Date.valueOf(request.mealDate()),
            request.mealType()
        );
    }

    // Find or create a meal plan
    private int getOrCreatePlan(int userId) {

        List<Integer> plans = jdbcTemplate.query(
            """
            SELECT TOP 1 Plan_ID
            FROM dbo.MEAL_PLANS
            WHERE User_ID = ?
            ORDER BY Plan_ID
            """,
            (rs, rowNum) -> rs.getInt(1),
            userId
        );

        if (!plans.isEmpty()) {
            return plans.getFirst();
        }

        return jdbcTemplate.queryForObject(
            """
            INSERT INTO dbo.MEAL_PLANS (User_ID)
            OUTPUT INSERTED.Plan_ID
            VALUES (?)
            """,
            Integer.class,
            userId
        );
    }

    // Save a recipe only if it does not exist
    private int getOrCreateRecipe(
            int spoonacularId,
            String recipeName) {

        List<Integer> recipes = jdbcTemplate.query(
            """
            SELECT Recipe_ID
            FROM dbo.RECIPES WITH (UPDLOCK, HOLDLOCK)
            WHERE Spoonacular_ID = ?
            """,
            (rs, rowNum) -> rs.getInt(1),
            spoonacularId
        );

        if (!recipes.isEmpty()) {
            return recipes.getFirst();
        }

        return jdbcTemplate.queryForObject(
            """
            INSERT INTO dbo.RECIPES (
                Spoonacular_ID,
                Recipe_Name
            )
            OUTPUT INSERTED.Recipe_ID
            VALUES (?, ?)
            """,
            Integer.class,
            spoonacularId,
            recipeName
        );
    }

    // Reschedule an existing meal
    public int updateMeal(
            int userId,
            int planItemId,
            LocalDate mealDate,
            String mealType) {

        String sql = """
            UPDATE mpi
            SET Meal_Date = ?,
                Meal_Type = ?
            FROM dbo.MEAL_PLAN_ITEMS mpi
            INNER JOIN dbo.MEAL_PLANS mp
                ON mpi.Plan_ID = mp.Plan_ID
            WHERE mpi.Plan_Item_ID = ?
                AND mp.User_ID = ?
            """;

        return jdbcTemplate.update(
            sql,
            Date.valueOf(mealDate),
            mealType,
            planItemId,
            userId
        );
    }

    // Remove a scheduled meal
    public int deleteMeal(int userId, int planItemId) {

        String sql = """
            DELETE mpi
            FROM dbo.MEAL_PLAN_ITEMS mpi
            INNER JOIN dbo.MEAL_PLANS mp
                ON mpi.Plan_ID = mp.Plan_ID
            WHERE mpi.Plan_Item_ID = ?
                AND mp.User_ID = ?
            """;

        return jdbcTemplate.update(
            sql,
            planItemId,
            userId
        );
    }
}

package dao;

import model.Food;
import util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * FoodDAO.java — Data Access Object for Food operations.
 *
 * SQL operations covered:
 *  ✅ CREATE  → addFood()
 *  ✅ READ    → getAllFoods(), getFoodById(), getFoodsByCategory()
 *  ✅ UPDATE  → updateFood()
 *  ✅ DELETE  → deleteFood()
 */
public class FoodDAO {

    // ─────────────────────────────────────────────────────────────────────────
    // CREATE — Admin adds a new food item
    // ─────────────────────────────────────────────────────────────────────────
    public boolean addFood(Food food) {
        String sql = "INSERT INTO foods (name, description, price, category, image_url, available) VALUES (?, ?, ?, ?, ?, ?)";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1,  food.getName());
            ps.setString(2,  food.getDescription());
            ps.setDouble(3,  food.getPrice());
            ps.setString(4,  food.getCategory());
            ps.setString(5,  food.getImageUrl());
            ps.setBoolean(6, food.isAvailable());

            return ps.executeUpdate() > 0;

        } catch (SQLException e) {
            System.err.println("[FoodDAO.addFood] " + e.getMessage());
            return false;
        }
    }

    // ─────────────────────────────────────────────────────────────────────────
    // READ — All available food items (shown in the menu page)
    // ─────────────────────────────────────────────────────────────────────────
    public List<Food> getAllFoods() {
        List<Food> list = new ArrayList<>();
        String sql = "SELECT * FROM foods WHERE available = true ORDER BY category, name";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                list.add(mapRow(rs));
            }

        } catch (SQLException e) {
            System.err.println("[FoodDAO.getAllFoods] " + e.getMessage());
        }
        return list;
    }

    // ─────────────────────────────────────────────────────────────────────────
    // READ — All foods including unavailable ones (Admin use)
    // ─────────────────────────────────────────────────────────────────────────
    public List<Food> getAllFoodsAdmin() {
        List<Food> list = new ArrayList<>();
        String sql = "SELECT * FROM foods ORDER BY id DESC";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                list.add(mapRow(rs));
            }

        } catch (SQLException e) {
            System.err.println("[FoodDAO.getAllFoodsAdmin] " + e.getMessage());
        }
        return list;
    }

    // ─────────────────────────────────────────────────────────────────────────
    // READ — Single food item by ID (used for update form pre-fill)
    // ─────────────────────────────────────────────────────────────────────────
    public Food getFoodById(int foodId) {
        String sql = "SELECT * FROM foods WHERE id = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, foodId);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapRow(rs);
                }
            }

        } catch (SQLException e) {
            System.err.println("[FoodDAO.getFoodById] " + e.getMessage());
        }
        return null;
    }

    // ─────────────────────────────────────────────────────────────────────────
    // READ — Filter by category (used for AJAX or category tabs in menu)
    // ─────────────────────────────────────────────────────────────────────────
    public List<Food> getFoodsByCategory(String category) {
        List<Food> list = new ArrayList<>();
        String sql = "SELECT * FROM foods WHERE category = ? AND available = true ORDER BY name";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, category);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }

        } catch (SQLException e) {
            System.err.println("[FoodDAO.getFoodsByCategory] " + e.getMessage());
        }
        return list;
    }

    // ─────────────────────────────────────────────────────────────────────────
    // UPDATE — Admin edits food details
    // ─────────────────────────────────────────────────────────────────────────
    public boolean updateFood(Food food) {
        String sql = "UPDATE foods SET name=?, description=?, price=?, category=?, image_url=?, available=? WHERE id=?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1,  food.getName());
            ps.setString(2,  food.getDescription());
            ps.setDouble(3,  food.getPrice());
            ps.setString(4,  food.getCategory());
            ps.setString(5,  food.getImageUrl());
            ps.setBoolean(6, food.isAvailable());
            ps.setInt(7,     food.getId());

            return ps.executeUpdate() > 0;

        } catch (SQLException e) {
            System.err.println("[FoodDAO.updateFood] " + e.getMessage());
            return false;
        }
    }

    // ─────────────────────────────────────────────────────────────────────────
    // DELETE — Admin removes a food item
    // ─────────────────────────────────────────────────────────────────────────
    public boolean deleteFood(int foodId) {
        String sql = "DELETE FROM foods WHERE id = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, foodId);
            return ps.executeUpdate() > 0;

        } catch (SQLException e) {
            System.err.println("[FoodDAO.deleteFood] " + e.getMessage());
            return false;
        }
    }

    // ─────────────────────────────────────────────────────────────────────────
    // HELPER — Map a ResultSet row to a Food object
    // ─────────────────────────────────────────────────────────────────────────
    private Food mapRow(ResultSet rs) throws SQLException {
        Food f = new Food();
        f.setId(rs.getInt("id"));
        f.setName(rs.getString("name"));
        f.setDescription(rs.getString("description"));
        f.setPrice(rs.getDouble("price"));
        f.setCategory(rs.getString("category"));
        f.setImageUrl(rs.getString("image_url"));
        f.setAvailable(rs.getBoolean("available"));
        return f;
    }
}

package dao;

import model.User;
import util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * UserDAO.java — Data Access Object for User operations.
 *
 * Each method opens its own connection, executes the SQL, and closes it.
 * Using try-with-resources ensures connections/statements are always closed.
 *
 * SQL operations covered:
 *  ✅ CREATE  → registerUser()
 *  ✅ READ    → loginUser(), getUserById(), getAllUsers()
 *  ✅ UPDATE  → updateUser()
 *  ✅ DELETE  → deleteUser()
 */
public class UserDAO {

    // ─────────────────────────────────────────────────────────────────────────
    // CREATE — Register a new user
    // ─────────────────────────────────────────────────────────────────────────
    /**
     * Inserts a new user record into the `users` table.
     *
     * @param user  User object populated from the registration form
     * @return      true if the row was successfully inserted
     */
    public boolean registerUser(User user) {
        String sql = "INSERT INTO users (name, email, phone, password, address, role) VALUES (?, ?, ?, ?, ?, ?)";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, user.getName());
            ps.setString(2, user.getEmail());
            ps.setString(3, user.getPhone());
            ps.setString(4, user.getPassword());   // hash in production!
            ps.setString(5, user.getAddress());
            ps.setString(6, "USER");               // default role

            int rows = ps.executeUpdate();
            return rows > 0;

        } catch (SQLException e) {
            System.err.println("[UserDAO.registerUser] " + e.getMessage());
            return false;
        }
    }

    // ─────────────────────────────────────────────────────────────────────────
    // READ — Authenticate a user (Login)
    // ─────────────────────────────────────────────────────────────────────────
    /**
     * Checks if a user with the given email AND password exists.
     * Returns the full User object (with role) on success, or null on failure.
     *
     * @param email     typed in login form
     * @param password  typed in login form (hashed in production)
     * @return          matching User or null
     */
    public User loginUser(String email, String password) {
        String sql = "SELECT * FROM users WHERE email = ? AND password = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, email);
            ps.setString(2, password);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapRow(rs);   // user found → return object
                }
            }

        } catch (SQLException e) {
            System.err.println("[UserDAO.loginUser] " + e.getMessage());
        }
        return null;  // login failed
    }

    // ─────────────────────────────────────────────────────────────────────────
    // READ — Get a single user by their primary key
    // ─────────────────────────────────────────────────────────────────────────
    public User getUserById(int userId) {
        String sql = "SELECT * FROM users WHERE id = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, userId);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapRow(rs);
                }
            }

        } catch (SQLException e) {
            System.err.println("[UserDAO.getUserById] " + e.getMessage());
        }
        return null;
    }

    // ─────────────────────────────────────────────────────────────────────────
    // READ — Get all registered users (Admin feature)
    // ─────────────────────────────────────────────────────────────────────────
    public List<User> getAllUsers() {
        List<User> users = new ArrayList<>();
        String sql = "SELECT * FROM users ORDER BY id DESC";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                users.add(mapRow(rs));
            }

        } catch (SQLException e) {
            System.err.println("[UserDAO.getAllUsers] " + e.getMessage());
        }
        return users;
    }

    // ─────────────────────────────────────────────────────────────────────────
    // UPDATE — Edit profile details
    // ─────────────────────────────────────────────────────────────────────────
    /**
     * Updates name, phone, address, and password for an existing user.
     *
     * @param user  User object with updated fields (id must be set correctly)
     * @return      true if at least one row was affected
     */
    public boolean updateUser(User user) {
        String sql = "UPDATE users SET name = ?, phone = ?, address = ?, password = ? WHERE id = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, user.getName());
            ps.setString(2, user.getPhone());
            ps.setString(3, user.getAddress());
            ps.setString(4, user.getPassword());
            ps.setInt(5,    user.getId());

            int rows = ps.executeUpdate();
            return rows > 0;

        } catch (SQLException e) {
            System.err.println("[UserDAO.updateUser] " + e.getMessage());
            return false;
        }
    }

    // ─────────────────────────────────────────────────────────────────────────
    // DELETE — Remove user account
    // ─────────────────────────────────────────────────────────────────────────
    public boolean deleteUser(int userId) {
        String sql = "DELETE FROM users WHERE id = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, userId);
            int rows = ps.executeUpdate();
            return rows > 0;

        } catch (SQLException e) {
            System.err.println("[UserDAO.deleteUser] " + e.getMessage());
            return false;
        }
    }

    // ─────────────────────────────────────────────────────────────────────────
    // HELPER — Map a ResultSet row to a User object
    // ─────────────────────────────────────────────────────────────────────────
    private User mapRow(ResultSet rs) throws SQLException {
        User u = new User();
        u.setId(rs.getInt("id"));
        u.setName(rs.getString("name"));
        u.setEmail(rs.getString("email"));
        u.setPhone(rs.getString("phone"));
        u.setPassword(rs.getString("password"));
        u.setAddress(rs.getString("address"));
        u.setRole(rs.getString("role"));
        return u;
    }
}

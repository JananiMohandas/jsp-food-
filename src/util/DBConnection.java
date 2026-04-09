package util;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

/**
 * DBConnection.java
 * Utility class that provides a static method to get a JDBC connection to
 * MySQL.
 * All DAO classes call this to obtain a database connection.
 */
public class DBConnection {

    // ─── Change these to match your MySQL setup ───────────────────────────────
    private static final String URL = "jdbc:mysql://localhost:3306/foodapp?useSSL=false&serverTimezone=UTC";
    private static final String USERNAME = "root"; // your MySQL username
    private static final String PASSWORD = "amji.tce@670137"; // your MySQL password
    // ──────────────────────────────────────────────────────────────────────────

    static {
        try {
            // Load the MySQL JDBC Driver class into memory
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            System.err.println("[DBConnection] MySQL Driver not found: " + e.getMessage());
            throw new RuntimeException("MySQL JDBC Driver not found. Add mysql-connector-java.jar to WEB-INF/lib/", e);
        }
    }

    /**
     * Returns a new Connection to the foodapp database.
     * Remember to close() this connection after use (use try-with-resources).
     */
    public static Connection getConnection() throws SQLException {
        return DriverManager.getConnection(URL, USERNAME, PASSWORD);
    }
}

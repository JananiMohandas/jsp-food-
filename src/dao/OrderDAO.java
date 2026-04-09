package dao;

import model.Order;
import model.OrderItem;
import util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;

/**
 * OrderDAO.java — Data Access Object for Order operations.
 *
 * SQL operations covered:
 *  ✅ CREATE  → placeOrder()
 *  ✅ READ    → getOrdersByUserId(), getAllOrders(), getOrderItems()
 *  ✅ UPDATE  → updateOrderStatus()
 */
public class OrderDAO {

    // ─────────────────────────────────────────────────────────────────────────
    // CREATE — Place an order (insert into orders + order_items atomically)
    // ─────────────────────────────────────────────────────────────────────────
    /**
     * Inserts a new order and all its line-items inside a single transaction.
     * If anything fails the entire transaction is rolled back.
     *
     * @param order    Order object (userId, totalAmount, deliveryAddress already set)
     * @param cartItems  Map of foodId → {quantity, price}  — built from session cart
     * @return         generated order ID on success, -1 on failure
     */
    public int placeOrder(Order order, Map<Integer, int[]> cartItems) {
        String insertOrder = "INSERT INTO orders (user_id, total_amount, status, delivery_address) VALUES (?, ?, 'PENDING', ?)";
        String insertItem  = "INSERT INTO order_items (order_id, food_id, quantity, price) VALUES (?, ?, ?, ?)";

        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false); // ← start transaction

            // Step 1: Insert the header row into orders
            int generatedOrderId = -1;
            try (PreparedStatement ps = conn.prepareStatement(insertOrder, Statement.RETURN_GENERATED_KEYS)) {
                ps.setInt(1,    order.getUserId());
                ps.setDouble(2, order.getTotalAmount());
                ps.setString(3, order.getDeliveryAddress());
                ps.executeUpdate();

                try (ResultSet keys = ps.getGeneratedKeys()) {
                    if (keys.next()) {
                        generatedOrderId = keys.getInt(1);
                    }
                }
            }

            if (generatedOrderId == -1) {
                conn.rollback();
                return -1;
            }

            // Step 2: Insert each cart item as an order_items row
            try (PreparedStatement ps = conn.prepareStatement(insertItem)) {
                for (Map.Entry<Integer, int[]> entry : cartItems.entrySet()) {
                    int foodId   = entry.getKey();
                    int qty      = entry.getValue()[0];
                    double price = entry.getValue()[1]; // stored as int paise? keep as double
                    ps.setInt(1,    generatedOrderId);
                    ps.setInt(2,    foodId);
                    ps.setInt(3,    qty);
                    ps.setDouble(4, price);
                    ps.addBatch();
                }
                ps.executeBatch();
            }

            conn.commit(); // ← commit transaction
            return generatedOrderId;

        } catch (SQLException e) {
            System.err.println("[OrderDAO.placeOrder] " + e.getMessage());
            try { if (conn != null) conn.rollback(); } catch (SQLException ex) { /* ignore */ }
            return -1;
        } finally {
            try { if (conn != null) conn.close(); } catch (SQLException ex) { /* ignore */ }
        }
    }

    // ─────────────────────────────────────────────────────────────────────────
    // READ — Get all orders for a specific user (My Orders page)
    // ─────────────────────────────────────────────────────────────────────────
    public List<Order> getOrdersByUserId(int userId) {
        List<Order> orders = new ArrayList<>();
        String sql = "SELECT * FROM orders WHERE user_id = ? ORDER BY order_date DESC";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, userId);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    orders.add(mapOrderRow(rs));
                }
            }

        } catch (SQLException e) {
            System.err.println("[OrderDAO.getOrdersByUserId] " + e.getMessage());
        }
        return orders;
    }

    // ─────────────────────────────────────────────────────────────────────────
    // READ — Get ALL orders in the system (Admin dashboard)
    // ─────────────────────────────────────────────────────────────────────────
    public List<Order> getAllOrders() {
        List<Order> orders = new ArrayList<>();
        String sql = "SELECT * FROM orders ORDER BY order_date DESC";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                orders.add(mapOrderRow(rs));
            }

        } catch (SQLException e) {
            System.err.println("[OrderDAO.getAllOrders] " + e.getMessage());
        }
        return orders;
    }

    // ─────────────────────────────────────────────────────────────────────────
    // READ — Get line items for a specific order (Order detail view)
    // ─────────────────────────────────────────────────────────────────────────
    public List<OrderItem> getOrderItems(int orderId) {
        List<OrderItem> items = new ArrayList<>();
        // JOIN to bring in food name for display
        String sql = "SELECT oi.*, f.name AS food_name " +
                     "FROM order_items oi " +
                     "JOIN foods f ON oi.food_id = f.id " +
                     "WHERE oi.order_id = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, orderId);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    OrderItem item = new OrderItem();
                    item.setId(rs.getInt("id"));
                    item.setOrderId(rs.getInt("order_id"));
                    item.setFoodId(rs.getInt("food_id"));
                    item.setFoodName(rs.getString("food_name"));
                    item.setQuantity(rs.getInt("quantity"));
                    item.setPrice(rs.getDouble("price"));
                    items.add(item);
                }
            }

        } catch (SQLException e) {
            System.err.println("[OrderDAO.getOrderItems] " + e.getMessage());
        }
        return items;
    }

    // ─────────────────────────────────────────────────────────────────────────
    // UPDATE — Admin changes order status
    // ─────────────────────────────────────────────────────────────────────────
    public boolean updateOrderStatus(int orderId, String status) {
        String sql = "UPDATE orders SET status = ? WHERE id = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, status);
            ps.setInt(2, orderId);
            return ps.executeUpdate() > 0;

        } catch (SQLException e) {
            System.err.println("[OrderDAO.updateOrderStatus] " + e.getMessage());
            return false;
        }
    }

    // ─────────────────────────────────────────────────────────────────────────
    // HELPER — Map a ResultSet row to an Order object
    // ─────────────────────────────────────────────────────────────────────────
    private Order mapOrderRow(ResultSet rs) throws SQLException {
        Order o = new Order();
        o.setId(rs.getInt("id"));
        o.setUserId(rs.getInt("user_id"));
        o.setTotalAmount(rs.getDouble("total_amount"));
        o.setStatus(rs.getString("status"));
        o.setOrderDate(rs.getTimestamp("order_date"));
        o.setDeliveryAddress(rs.getString("delivery_address"));
        return o;
    }
}

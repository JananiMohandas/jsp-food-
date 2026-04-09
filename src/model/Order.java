package model;

import java.sql.Timestamp;

/**
 * Order.java — Model / Java Bean
 * Represents a placed food order.
 * Maps to the `orders` table; related items are in `order_items`.
 */
public class Order {

    private int       id;
    private int       userId;
    private double    totalAmount;
    private String    status;       // "PENDING", "CONFIRMED", "DELIVERED", "CANCELLED"
    private Timestamp orderDate;
    private String    deliveryAddress;

    // ─── No-arg constructor ──────────────────────────────────────────────────
    public Order() {}

    // ─── All-arg constructor ─────────────────────────────────────────────────
    public Order(int id, int userId, double totalAmount, String status,
                 Timestamp orderDate, String deliveryAddress) {
        this.id              = id;
        this.userId          = userId;
        this.totalAmount     = totalAmount;
        this.status          = status;
        this.orderDate       = orderDate;
        this.deliveryAddress = deliveryAddress;
    }

    // ─── Getters & Setters ───────────────────────────────────────────────────
    public int    getId()       { return id; }
    public void   setId(int id) { this.id = id; }

    public int  getUserId()           { return userId; }
    public void setUserId(int uid)    { this.userId = uid; }

    public double getTotal()             { return totalAmount; }
    public void   setTotal(double t)     { this.totalAmount = t; }

    // alias used in JSP
    public double getTotalAmount()           { return totalAmount; }
    public void   setTotalAmount(double t)   { this.totalAmount = t; }

    public String getStatus()          { return status; }
    public void   setStatus(String s)  { this.status = s; }

    public Timestamp getOrderDate()              { return orderDate; }
    public void      setOrderDate(Timestamp ts)  { this.orderDate = ts; }

    public String getDeliveryAddress()           { return deliveryAddress; }
    public void   setDeliveryAddress(String da)  { this.deliveryAddress = da; }

    @Override
    public String toString() {
        return "Order{id=" + id + ", userId=" + userId + ", total=" + totalAmount + ", status='" + status + "'}";
    }
}

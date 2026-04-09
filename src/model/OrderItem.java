package model;

/**
 * OrderItem.java — Model / Java Bean
 * Represents a single line-item inside an order (one food + quantity).
 * Maps to the `order_items` table.
 */
public class OrderItem {

    private int    id;
    private int    orderId;
    private int    foodId;
    private String foodName;   // joined from foods table for display
    private int    quantity;
    private double price;      // unit price at time of order

    // ─── No-arg constructor ──────────────────────────────────────────────────
    public OrderItem() {}

    // ─── All-arg constructor ─────────────────────────────────────────────────
    public OrderItem(int id, int orderId, int foodId, String foodName, int quantity, double price) {
        this.id       = id;
        this.orderId  = orderId;
        this.foodId   = foodId;
        this.foodName = foodName;
        this.quantity = quantity;
        this.price    = price;
    }

    // ─── Getters & Setters ───────────────────────────────────────────────────
    public int    getId()       { return id; }
    public void   setId(int id) { this.id = id; }

    public int  getOrderId()         { return orderId; }
    public void setOrderId(int oid)  { this.orderId = oid; }

    public int  getFoodId()          { return foodId; }
    public void setFoodId(int fid)   { this.foodId = fid; }

    public String getFoodName()           { return foodName; }
    public void   setFoodName(String fn)  { this.foodName = fn; }

    public int  getQuantity()          { return quantity; }
    public void setQuantity(int q)     { this.quantity = q; }

    public double getPrice()           { return price; }
    public void   setPrice(double p)   { this.price = p; }

    /** Convenience method for displaying subtotal in JSP */
    public double getSubtotal() { return price * quantity; }

    @Override
    public String toString() {
        return "OrderItem{foodId=" + foodId + ", foodName='" + foodName + "', qty=" + quantity + ", price=" + price + "}";
    }
}

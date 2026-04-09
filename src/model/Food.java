package model;

/**
 * Food.java — Model / Java Bean
 * Represents a food item available in the menu.
 * Fields map directly to columns in the `foods` table in MySQL.
 */
public class Food {

    private int     id;
    private String  name;
    private String  description;
    private double  price;
    private String  category;   // e.g. "Starters", "Main Course", "Drinks", "Desserts"
    private String  imageUrl;   // relative path like "images/burger.jpg"
    private boolean available;  // true = shown in menu, false = hidden

    // ─── No-arg constructor ──────────────────────────────────────────────────
    public Food() {}

    // ─── All-arg constructor ─────────────────────────────────────────────────
    public Food(int id, String name, String description, double price,
                String category, String imageUrl, boolean available) {
        this.id          = id;
        this.name        = name;
        this.description = description;
        this.price       = price;
        this.category    = category;
        this.imageUrl    = imageUrl;
        this.available   = available;
    }

    // ─── Getters & Setters ───────────────────────────────────────────────────
    public int    getId()       { return id; }
    public void   setId(int id) { this.id = id; }

    public String getName()          { return name; }
    public void   setName(String n)  { this.name = n; }

    public String getDescription()         { return description; }
    public void   setDescription(String d) { this.description = d; }

    public double getPrice()           { return price; }
    public void   setPrice(double p)   { this.price = p; }

    public String getCategory()          { return category; }
    public void   setCategory(String c)  { this.category = c; }

    public String getImageUrl()             { return imageUrl; }
    public void   setImageUrl(String url)   { this.imageUrl = url; }

    public boolean isAvailable()             { return available; }
    public void    setAvailable(boolean av)  { this.available = av; }

    @Override
    public String toString() {
        return "Food{id=" + id + ", name='" + name + "', price=" + price + ", category='" + category + "'}";
    }
}

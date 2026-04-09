package model;

/**
 * User.java — Model / Java Bean
 * Represents a registered user of the food ordering application.
 * Fields map directly to columns in the `users` table in MySQL.
 */
public class User {

    private int    id;
    private String name;
    private String email;
    private String phone;
    private String password;   // stored as plain-text here; hash it in production
    private String address;
    private String role;       // "USER" or "ADMIN"

    // ─── No-arg constructor (required by Java Beans spec) ────────────────────
    public User() {}

    // ─── All-arg constructor ─────────────────────────────────────────────────
    public User(int id, String name, String email, String phone,
                String password, String address, String role) {
        this.id       = id;
        this.name     = name;
        this.email    = email;
        this.phone    = phone;
        this.password = password;
        this.address  = address;
        this.role     = role;
    }

    // ─── Getters & Setters ───────────────────────────────────────────────────
    public int    getId()       { return id; }
    public void   setId(int id) { this.id = id; }

    public String getName()          { return name; }
    public void   setName(String n)  { this.name = n; }

    public String getEmail()           { return email; }
    public void   setEmail(String e)   { this.email = e; }

    public String getPhone()           { return phone; }
    public void   setPhone(String p)   { this.phone = p; }

    public String getPassword()          { return password; }
    public void   setPassword(String pw) { this.password = pw; }

    public String getAddress()           { return address; }
    public void   setAddress(String a)   { this.address = a; }

    public String getRole()            { return role; }
    public void   setRole(String r)    { this.role = r; }

    @Override
    public String toString() {
        return "User{id=" + id + ", name='" + name + "', email='" + email + "', role='" + role + "'}";
    }
}

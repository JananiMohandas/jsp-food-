-- ============================================================
--  foodapp.sql — MySQL Database Setup Script
--  Run this ONCE before starting the application.
--
--  How to run:
--    Option A (Terminal):
--      mysql -u root -p < foodapp.sql
--
--    Option B (MySQL Workbench):
--      Open this file → Execute All (⚡ button)
--
--    Option C (MySQL command line):
--      source /path/to/foodapp.sql
-- ============================================================

-- Step 1: Create the database
CREATE DATABASE IF NOT EXISTS foodapp
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

-- Step 2: Use it
USE foodapp;

-- ============================================================
--  TABLE: users
--  Stores registered customer and admin accounts.
-- ============================================================
CREATE TABLE IF NOT EXISTS users (
  id         INT           AUTO_INCREMENT PRIMARY KEY,
  name       VARCHAR(100)  NOT NULL,
  email      VARCHAR(150)  NOT NULL UNIQUE,        -- must be unique for login
  phone      VARCHAR(15)   NOT NULL,
  password   VARCHAR(255)  NOT NULL,               -- store hashed in production!
  address    TEXT,
  role       ENUM('USER','ADMIN') DEFAULT 'USER',  -- role-based access control
  created_at TIMESTAMP     DEFAULT CURRENT_TIMESTAMP
);

-- ============================================================
--  TABLE: foods
--  Stores food menu items.
-- ============================================================
CREATE TABLE IF NOT EXISTS foods (
  id          INT           AUTO_INCREMENT PRIMARY KEY,
  name        VARCHAR(150)  NOT NULL,
  description TEXT,
  price       DECIMAL(10,2) NOT NULL,
  category    VARCHAR(50)   NOT NULL,   -- Starters, Main Course, Fast Food, etc.
  image_url   VARCHAR(255),             -- relative path like "images/burger.jpg"
  available   BOOLEAN       DEFAULT TRUE,
  created_at  TIMESTAMP     DEFAULT CURRENT_TIMESTAMP
);

-- ============================================================
--  TABLE: orders
--  One row per order placed by a user.
-- ============================================================
CREATE TABLE IF NOT EXISTS orders (
  id               INT            AUTO_INCREMENT PRIMARY KEY,
  user_id          INT            NOT NULL,
  total_amount     DECIMAL(10,2)  NOT NULL,
  status           ENUM('PENDING','CONFIRMED','DELIVERED','CANCELLED') DEFAULT 'PENDING',
  delivery_address TEXT,
  order_date       TIMESTAMP      DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- ============================================================
--  TABLE: order_items
--  Individual food items within each order.
-- ============================================================
CREATE TABLE IF NOT EXISTS order_items (
  id        INT            AUTO_INCREMENT PRIMARY KEY,
  order_id  INT            NOT NULL,
  food_id   INT            NOT NULL,
  quantity  INT            NOT NULL DEFAULT 1,
  price     DECIMAL(10,2)  NOT NULL,   -- unit price at time of order
  FOREIGN KEY (order_id) REFERENCES orders(id)  ON DELETE CASCADE,
  FOREIGN KEY (food_id)  REFERENCES foods(id)   ON DELETE CASCADE
);

-- ============================================================
--  SEED DATA — Admin Account
--  Login:  admin@foodapp.com / admin123
-- ============================================================
INSERT INTO users (name, email, phone, password, address, role)
VALUES ('Admin User', 'admin@foodapp.com', '9000000000', 'admin123', 'Admin Office', 'ADMIN')
ON DUPLICATE KEY UPDATE id = id;  -- skip if already inserted

-- ============================================================
--  SEED DATA — Sample Food Items
-- ============================================================
INSERT INTO foods (name, description, price, category, image_url, available) VALUES
-- Starters
('Veg Spring Rolls',    'Crispy rolls stuffed with veggies',         99.00,  'Starters',    '', TRUE),
('Chicken Tikka',       'Grilled chicken with aromatic spices',      199.00, 'Starters',    '', TRUE),
('Paneer Tikka',        'Marinated cottage cheese grilled to perfection', 179.00, 'Starters','', TRUE),

-- Main Course
('Butter Chicken',      'Tender chicken in rich tomato-butter gravy',349.00, 'Main Course', '', TRUE),
('Paneer Butter Masala','Cottage cheese in creamy tomato gravy',     299.00, 'Main Course', '', TRUE),
('Dal Makhani',         'Slow-cooked black lentils with cream',      249.00, 'Main Course', '', TRUE),
('Biryani (Chicken)',   'Fragrant rice layered with spiced chicken',  369.00, 'Main Course', '', TRUE),

-- Fast Food
('Veg Burger',          'Crispy patty with fresh veggies & sauce',   149.00, 'Fast Food',   '', TRUE),
('Chicken Burger',      'Juicy chicken fillet with lettuce & mayo',  199.00, 'Fast Food',   '', TRUE),
('French Fries',        'Golden crispy fries with dip',               89.00, 'Fast Food',   '', TRUE),

-- Pizza
('Margherita Pizza',    'Classic tomato sauce with mozzarella',      299.00, 'Pizza',       '', TRUE),
('Chicken BBQ Pizza',   'BBQ chicken on tangy sauce',                 379.00, 'Pizza',       '', TRUE),

-- Desserts
('Gulab Jamun',         'Soft milk-solid balls in sugar syrup',       99.00, 'Desserts',    '', TRUE),
('Chocolate Brownie',   'Warm fudgy brownie with ice cream',         149.00, 'Desserts',    '', TRUE),

-- Drinks
('Mango Lassi',         'Chilled yoghurt mango drink',                89.00, 'Drinks',      '', TRUE),
('Cold Coffee',         'Creamy cold coffee with ice cream',          129.00, 'Drinks',      '', TRUE),
('Fresh Lime Soda',     'Refreshing lime soda sweet or salted',        59.00, 'Drinks',      '', TRUE)
ON DUPLICATE KEY UPDATE id = id;

-- ============================================================
--  Verify Tables Were Created Successfully
-- ============================================================
SHOW TABLES;
SELECT COUNT(*) AS total_foods FROM foods;
SELECT email, role FROM users;

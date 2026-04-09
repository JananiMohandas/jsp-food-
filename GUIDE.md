# 🍕 FoodApp — Complete Step-by-Step Guide
### JSP + Servlets + MySQL | MVC Architecture | Apache Tomcat

---

## 📁 Final Project Structure

```
jsp-food/
├── database/
│   └── foodapp.sql          ← Run this in MySQL FIRST
├── src/
│   ├── util/DBConnection.java
│   ├── model/  (User, Food, Order, OrderItem)
│   ├── dao/    (UserDAO, FoodDAO, OrderDAO)
│   └── controller/ (UserServlet, FoodServlet, OrderServlet)
└── WebContent/
    ├── index.jsp, login.jsp, signup.jsp, menu.jsp
    ├── cart.jsp, orders.jsp, profile.jsp
    ├── admin/ (dashboard.jsp, manage-food.jsp, manage-orders.jsp)
    ├── css/style.css, js/script.js
    └── WEB-INF/web.xml
```

---

## 🏗️ MVC Architecture

```
Browser  →  Servlet (Controller)  →  DAO (Model)  →  MySQL
                    ↓ sets request attributes
              JSP (View) renders HTML for the user
```

---

## 📦 PHASE 1 — Install Software

### Step 1: Java JDK 17+
```bash
java -version          # check existing
brew install openjdk@17   # or download from oracle.com
```

### Step 2: MySQL
```bash
brew install mysql
brew services start mysql
mysql_secure_installation    # set root password
```

### Step 3: Apache Tomcat 10
- Download from https://tomcat.apache.org/download-10.cgi (Core → zip)
- Extract to ~/tomcat

**Tomcat folders:**
```
~/tomcat/
├── bin/       ← startup.sh, shutdown.sh
├── lib/       ← servlet-api.jar is here
├── logs/      ← catalina.out (read this when debugging)
├── webapps/   ← ⭐ place your project here
└── work/      ← delete this to clear JSP cache
```

### Step 4: MySQL JDBC JAR
1. Download from https://mvnrepository.com/artifact/mysql/mysql-connector-java
2. Place at: `WebContent/WEB-INF/lib/mysql-connector-java-8.x.x.jar`

---

## 🗄️ PHASE 2 — Database Setup

### Step 5: Run the SQL Script
```bash
# In Terminal:
mysql -u root -p < /Users/jananimohandass/vscode/jsp-food/database/foodapp.sql
```

### Verify it worked:
```sql
USE foodapp;
SHOW TABLES;           -- should show 4 tables
SELECT email, role FROM users;   -- admin@foodapp.com ADMIN
SELECT COUNT(*) FROM foods;      -- 17
```

### Step 6: Update DBConnection.java
```java
// src/util/DBConnection.java — set your MySQL password:
private static final String PASSWORD = "your_password_here";
```

---

## ⚙️ PHASE 3 — Compile Java Files

### Step 7: Create output folder
```bash
mkdir -p /Users/jananimohandass/vscode/jsp-food/WebContent/WEB-INF/classes
```

### Step 8: Compile all Java sources
```bash
cd /Users/jananimohandass/vscode/jsp-food

javac \
  -cp "WebContent/WEB-INF/lib/mysql-connector-java-8.x.x.jar:~/tomcat/lib/servlet-api.jar" \
  -d WebContent/WEB-INF/classes \
  src/util/DBConnection.java \
  src/model/User.java src/model/Food.java src/model/Order.java src/model/OrderItem.java \
  src/dao/UserDAO.java src/dao/FoodDAO.java src/dao/OrderDAO.java \
  src/controller/UserServlet.java src/controller/FoodServlet.java src/controller/OrderServlet.java
```
> On Windows: replace `:` with `;` in classpath

---

## 🚀 PHASE 4 — Deploy to Tomcat

### Step 9: Copy to webapps
```bash
cp -r /Users/jananimohandass/vscode/jsp-food/WebContent \
      ~/tomcat/webapps/foodapp
```

### Step 10: Start Tomcat
```bash
chmod +x ~/tomcat/bin/*.sh    # first time only
~/tomcat/bin/startup.sh
tail -f ~/tomcat/logs/catalina.out  # watch for errors
```
Look for: `INFO: Server startup in [XXXX] milliseconds`

Stop with: `~/tomcat/bin/shutdown.sh`

---

## 🌐 PHASE 5 — Open in Browser

| Page          | URL |
|---------------|-----|
| Home          | http://localhost:8080/foodapp/ |
| Login         | http://localhost:8080/foodapp/login.jsp |
| Sign Up       | http://localhost:8080/foodapp/signup.jsp |
| Menu          | http://localhost:8080/foodapp/food?action=list |
| Cart          | http://localhost:8080/foodapp/order?action=viewCart |
| My Orders     | http://localhost:8080/foodapp/order?action=myOrders |
| Admin Panel   | http://localhost:8080/foodapp/admin/dashboard.jsp |

---

## 🧪 PHASE 6 — Testing

1. **Sign Up** → `/signup.jsp` → fill form → "Account created!" shows
2. **Login** → `/login.jsp` → redirects to menu
3. **Admin Login** → email: `admin@foodapp.com` / pass: `admin123`
4. **Add to Cart** → menu page → click "+ Add to Cart"
5. **Place Order** → cart page → enter address → Place Order
6. **Admin Add Food** → Manage Foods → fill form → Add
7. **Admin Update Status** → Manage Orders → dropdown → ✓
8. **Update Profile** → Profile page → Save Changes
9. **Delete Account** → Profile → Danger Zone → confirm

---

## 🐛 Common Errors & Fixes

| Error | Cause | Fix |
|-------|-------|-----|
| ClassNotFoundException: com.mysql.cj.jdbc.Driver | MySQL JAR missing | Add JAR to WEB-INF/lib/ |
| HTTP 404 on /user, /food, /order | Servlet not deployed | Recompile + re-copy to webapps |
| HTTP 500 NullPointerException | DB connection failed | Check password in DBConnection.java |
| Access denied for 'root'@'localhost' | Wrong MySQL password | Fix in DBConnection.java |
| Communications link failure | MySQL not running | brew services start mysql |
| Menu shows no food | Table empty | Re-run foodapp.sql |
| javax.servlet not found | Wrong servlet-api.jar | Use from Tomcat lib/ folder |
| JSP changes not showing | Tomcat cache | shutdown → delete work/ → startup |
| Port 8080 in use | Another app using it | Edit conf/server.xml → change port |

---

## 🔁 JDBC Data Flow Example (Registration)

```
User fills signup form  →  POST /user?action=register
     ↓
UserServlet reads: name, email, password, phone, address
     ↓
Creates User bean → calls UserDAO.registerUser(user)
     ↓
UserDAO opens connection via DBConnection.getConnection()
PreparedStatement: INSERT INTO users (name, email, ...) VALUES (?,?,...)
ps.setString(1, name); ... ps.executeUpdate();
     ↓
Returns true → Servlet redirects to login.jsp?msg=registered
     ↓
login.jsp shows: "✅ Account created! Please log in."
```

---

## 📘 Key Concepts

| Term | Meaning |
|------|---------|
| Servlet | Java class handling HTTP (the Controller) |
| JSP | HTML + Java  code — the View |
| DAO | Database-only class — the Model helper |
| Session | Server memory storing who is logged in |
| PreparedStatement | Safe parameterized SQL — prevents injection |
| web.xml | Config registering Servlets and URL patterns |

---

## 🎓 Feature → Technology Map

| Feature | View | Controller | DAO | SQL |
|---------|------|-----------|-----|-----|
| Register | signup.jsp | UserServlet | UserDAO | INSERT users |
| Login | login.jsp | UserServlet | UserDAO | SELECT users |
| Update Profile | profile.jsp | UserServlet | UserDAO | UPDATE users |
| Delete Account | profile.jsp | UserServlet | UserDAO | DELETE users |
| View Menu | menu.jsp | FoodServlet | FoodDAO | SELECT foods |
| Add Food | manage-food.jsp | FoodServlet | FoodDAO | INSERT foods |
| Edit Food | manage-food.jsp | FoodServlet | FoodDAO | UPDATE foods |
| Delete Food | manage-food.jsp | FoodServlet | FoodDAO | DELETE foods |
| Add to Cart | menu.jsp | OrderServlet | Session | — |
| Place Order | cart.jsp | OrderServlet | OrderDAO | INSERT orders |
| My Orders | orders.jsp | OrderServlet | OrderDAO | SELECT orders |
| Update Status | manage-orders.jsp | OrderServlet | OrderDAO | UPDATE orders |

---
*Built with JSP · Servlets · DAO · MySQL · Apache Tomcat*

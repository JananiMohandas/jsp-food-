<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"
         import="java.util.List, model.Food, model.User" %>
<%
  // Security: redirect to login if not logged in
  if (session.getAttribute("loggedUser") == null) {
    response.sendRedirect(request.getContextPath() + "/login.jsp");
    return;
  }
  User user = (User) session.getAttribute("loggedUser");
  List<Food> foods = (List<Food>) request.getAttribute("foods");
  if (foods == null) foods = new java.util.ArrayList<>();
%>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8"/>
  <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
  <title>Menu — FoodApp</title>
  <meta name="description" content="Explore our full food menu and add items to your cart."/>
  <link rel="preconnect" href="https://fonts.googleapis.com"/>
  <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;500;600;700;800&display=swap" rel="stylesheet"/>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css"/>
</head>
<body>

<!-- ═══ NAVBAR ═════════════════════════════════════════════════ -->
<nav class="navbar">
  <div class="navbar-inner">
    <a href="${pageContext.request.contextPath}/index.jsp" class="navbar-brand">🍕 Food<span>App</span></a>
    <div class="navbar-links">
      <a href="${pageContext.request.contextPath}/food?action=list" class="active">Menu</a>
      <a href="${pageContext.request.contextPath}/order?action=viewCart">🛒 Cart</a>
      <a href="${pageContext.request.contextPath}/order?action=myOrders">My Orders</a>
      <a href="${pageContext.request.contextPath}/user?action=profile">Profile</a>
      <% if ("ADMIN".equals(session.getAttribute("userRole"))) { %>
        <a href="${pageContext.request.contextPath}/admin/dashboard.jsp">⚙️ Admin</a>
      <% } %>
      <a href="${pageContext.request.contextPath}/user?action=logout" class="btn-nav">Logout</a>
    </div>
  </div>
</nav>

<!-- ═══ PAGE HEADER ════════════════════════════════════════════ -->
<div class="page-header">
  <div class="container">
    <div>
      <div class="section-label">Our Selection</div>
      <h1>Food Menu</h1>
    </div>
    <p style="color:var(--text-muted); margin:0;">Hello, <strong style="color:var(--text-primary);"><%=user.getName()%></strong> 👋 What are you craving today?</p>
  </div>
</div>

<!-- ═══ MENU CONTENT ═══════════════════════════════════════════ -->
<main class="container menu-section">

  <!-- Category Filter Tabs -->
  <div class="category-tabs">
    <button class="category-tab active" data-category="All">All Items</button>
    <button class="category-tab" data-category="Starters">🥗 Starters</button>
    <button class="category-tab" data-category="Main Course">🍛 Main Course</button>
    <button class="category-tab" data-category="Fast Food">🍔 Fast Food</button>
    <button class="category-tab" data-category="Pizza">🍕 Pizza</button>
    <button class="category-tab" data-category="Desserts">🍰 Desserts</button>
    <button class="category-tab" data-category="Drinks">🥤 Drinks</button>
  </div>

  <!-- Food Grid -->
  <div id="foodGrid" class="food-grid">
    <% if (foods.isEmpty()) { %>
      <div class="empty-state" style="grid-column:1/-1;">
        <div class="icon">🍽️</div>
        <h3>No food items available</h3>
        <p>Check back soon — our chefs are cooking something amazing!</p>
      </div>
    <% } else {
         for (Food food : foods) {
           String emoji = getEmoji(food.getCategory());
    %>
    <div class="card food-card" data-category="<%=food.getCategory()%>">
      <div class="card-img-placeholder"><%=emoji%></div>
      <div class="card-body">
        <div class="card-category"><%=food.getCategory()%></div>
        <h3 class="card-title"><%=food.getName()%></h3>
        <p class="card-desc"><%=food.getDescription()%></p>
      </div>
      <div class="card-footer">
        <span class="price-tag">₹<%=String.format("%.2f", food.getPrice())%></span>
        <form method="POST" action="${pageContext.request.contextPath}/order" style="margin:0;">
          <input type="hidden" name="action" value="addToCart"/>
          <input type="hidden" name="foodId" value="<%=food.getId()%>"/>
          <button type="submit" class="btn btn-primary btn-sm btn-add-cart">+ Add to Cart</button>
        </form>
      </div>
    </div>
    <% }
       } %>
  </div>

  <!-- Empty category message (shown by JS) -->
  <div id="noFoodMsg" style="display:none;" class="empty-state">
    <div class="icon">🔍</div>
    <h3>No items in this category</h3>
    <p>Try another category above.</p>
  </div>

</main>

<!-- ═══ FOOTER ═════════════════════════════════════════════════ -->
<footer class="footer">
  <p>© 2024 <span>FoodApp</span>. Fresh food, delivered fast.</p>
</footer>

<script src="${pageContext.request.contextPath}/js/script.js"></script>
</body>
</html>
<%!
  // Helper method to pick an emoji for each food category
  private String getEmoji(String category) {
    if (category == null) return "🍽️";
    switch (category) {
      case "Starters":    return "🥗";
      case "Main Course": return "🍛";
      case "Fast Food":   return "🍔";
      case "Pizza":       return "🍕";
      case "Desserts":    return "🍰";
      case "Drinks":      return "🥤";
      default:            return "🍽️";
    }
  }
%>

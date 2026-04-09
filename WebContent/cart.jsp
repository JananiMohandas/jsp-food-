<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"
         import="java.util.List, java.util.Map, model.Food, model.User" %>
<%
  if (session.getAttribute("loggedUser") == null) {
    response.sendRedirect(request.getContextPath() + "/login.jsp");
    return;
  }
  User user = (User) session.getAttribute("loggedUser");

  @SuppressWarnings("unchecked")
  List<Map<String, Object>> cartItems = (List<Map<String, Object>>) request.getAttribute("cartItems");
  if (cartItems == null) cartItems = new java.util.ArrayList<>();

  Double grandTotal = (Double) request.getAttribute("grandTotal");
  if (grandTotal == null) grandTotal = 0.0;

  String error = request.getParameter("error");
%>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8"/>
  <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
  <title>My Cart — FoodApp</title>
  <meta name="description" content="Review your cart and place your order."/>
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
      <a href="${pageContext.request.contextPath}/food?action=list">Menu</a>
      <a href="${pageContext.request.contextPath}/order?action=viewCart" class="active">🛒 Cart</a>
      <a href="${pageContext.request.contextPath}/order?action=myOrders">My Orders</a>
      <a href="${pageContext.request.contextPath}/user?action=profile">Profile</a>
      <a href="${pageContext.request.contextPath}/user?action=logout" class="btn-nav">Logout</a>
    </div>
  </div>
</nav>

<!-- ═══ PAGE HEADER ════════════════════════════════════════════ -->
<div class="page-header">
  <div class="container">
    <div>
      <div class="section-label">Shopping</div>
      <h1>🛒 My Cart</h1>
    </div>
    <a href="${pageContext.request.contextPath}/food?action=list" class="btn btn-outline">← Continue Shopping</a>
  </div>
</div>

<main class="container">

  <!-- Flash messages -->
  <% if ("emptyCart".equals(error)) { %>
    <div class="alert alert-warning">⚠️ Your cart is empty. Add some items first!</div>
  <% } %>
  <% if ("orderFailed".equals(error)) { %>
    <div class="alert alert-danger">❌ Failed to place order. Please try again.</div>
  <% } %>

  <% if (cartItems.isEmpty()) { %>
    <!-- Empty cart -->
    <div class="empty-state" style="padding: 5rem 0;">
      <div class="icon">🛒</div>
      <h3>Your cart is empty</h3>
      <p>Looks like you haven't added anything yet.</p>
      <a href="${pageContext.request.contextPath}/food?action=list" class="btn btn-primary">Browse Menu</a>
    </div>
  <% } else { %>

    <div class="cart-layout">
      <!-- ── Left: Cart Items ── -->
      <div>
        <form method="POST" action="${pageContext.request.contextPath}/order" id="cartForm">
          <input type="hidden" name="action" value="updateCart"/>

          <div class="cart-items">
            <%
              for (Map<String, Object> item : cartItems) {
                Food   food     = (Food) item.get("food");
                int    qty      = (int)    item.get("quantity");
                double subtotal = (double) item.get("subtotal");
            %>
            <div class="cart-item">
              <div class="cart-item-emoji">
                <%
                  String cat = food.getCategory();
                  String em = "🍽️";
                  if ("Starters".equals(cat))    em = "🥗";
                  else if ("Main Course".equals(cat)) em = "🍛";
                  else if ("Fast Food".equals(cat))   em = "🍔";
                  else if ("Pizza".equals(cat))       em = "🍕";
                  else if ("Desserts".equals(cat))    em = "🍰";
                  else if ("Drinks".equals(cat))      em = "🥤";
                  out.print(em);
                %>
              </div>
              <div class="cart-item-details">
                <div class="cart-item-name"><%=food.getName()%></div>
                <div class="cart-item-price" data-price="<%=food.getPrice()%>">₹<%=String.format("%.2f", food.getPrice())%> each</div>
              </div>
              <!-- Qty control -->
              <div class="qty-control">
                <button type="button" class="qty-btn" data-action="dec">−</button>
                <input type="number" name="qty_<%=food.getId()%>" class="qty-input" value="<%=qty%>" min="1" max="20"/>
                <button type="button" class="qty-btn" data-action="inc">+</button>
              </div>
              <!-- Subtotal -->
              <div style="min-width:80px; text-align:right;">
                <strong data-subtotal style="color:var(--accent);">₹<%=String.format("%.2f", subtotal)%></strong>
              </div>
              <!-- Remove -->
              <a href="${pageContext.request.contextPath}/order?action=removeFromCart&foodId=<%=food.getId()%>"
                 style="color:var(--danger); font-size:1.2rem; margin-left:0.5rem;" title="Remove">✕</a>
            </div>
            <% } %>
          </div>

          <div class="mt-2">
            <button type="submit" class="btn btn-outline">🔄 Update Cart</button>
          </div>
        </form>
      </div>

      <!-- ── Right: Order Summary ── -->
      <div>
        <div class="order-summary">
          <h3 style="margin-bottom:1rem;">Order Summary</h3>

          <%
            for (Map<String, Object> item : cartItems) {
              Food   food     = (Food) item.get("food");
              int    qty      = (int)    item.get("quantity");
              double subtotal = (double) item.get("subtotal");
          %>
          <div class="summary-row">
            <span><%=food.getName()%> × <%=qty%></span>
            <span>₹<%=String.format("%.2f", subtotal)%></span>
          </div>
          <% } %>

          <div class="summary-row" style="margin-top:0.5rem;">
            <span>Delivery Fee</span>
            <span style="color:var(--success);">FREE</span>
          </div>

          <div class="summary-row summary-total">
            <span>Total</span>
            <span id="grandTotal">₹<%=String.format("%.2f", grandTotal)%></span>
          </div>

          <!-- Place Order Form -->
          <form method="POST" action="${pageContext.request.contextPath}/order" style="margin-top:1.5rem;">
            <input type="hidden" name="action" value="placeOrder"/>
            <div class="form-group">
              <label class="form-label" for="deliveryAddress">Delivery Address</label>
              <input type="text" id="deliveryAddress" name="deliveryAddress" class="form-control"
                     placeholder="Enter delivery address"
                     value="<%=user.getAddress() != null ? user.getAddress() : ""%>" required/>
            </div>
            <button type="submit" class="btn btn-primary btn-w100">
              🛍️ Place Order — ₹<%=String.format("%.2f", grandTotal)%>
            </button>
          </form>
        </div>
      </div>
    </div>
  <% } %>
</main>

<footer class="footer"><p>© 2024 <span>FoodApp</span></p></footer>
<script src="${pageContext.request.contextPath}/js/script.js"></script>
</body>
</html>

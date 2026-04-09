<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"
         import="java.util.List, model.Order, model.User" %>
<%
  if (session.getAttribute("loggedUser") == null) {
    response.sendRedirect(request.getContextPath() + "/login.jsp");
    return;
  }
  User user = (User) session.getAttribute("loggedUser");
  List<Order> orders = (List<Order>) request.getAttribute("orders");
  if (orders == null) orders = new java.util.ArrayList<>();

  String msg = request.getParameter("msg");
%>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8"/>
  <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
  <title>My Orders — FoodApp</title>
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
      <a href="${pageContext.request.contextPath}/order?action=viewCart">🛒 Cart</a>
      <a href="${pageContext.request.contextPath}/order?action=myOrders" class="active">My Orders</a>
      <a href="${pageContext.request.contextPath}/user?action=profile">Profile</a>
      <a href="${pageContext.request.contextPath}/user?action=logout" class="btn-nav">Logout</a>
    </div>
  </div>
</nav>

<!-- ═══ PAGE HEADER ════════════════════════════════════════════ -->
<div class="page-header">
  <div class="container">
    <div>
      <div class="section-label">History</div>
      <h1>📦 My Orders</h1>
    </div>
    <a href="${pageContext.request.contextPath}/food?action=list" class="btn btn-primary">+ Order More</a>
  </div>
</div>

<main class="container" style="padding-bottom:3rem;">

  <!-- Flash -->
  <% if ("placed".equals(msg)) { %>
    <div class="alert alert-success">🎉 Order placed successfully! We'll prepare it right away.</div>
  <% } %>

  <% if (orders.isEmpty()) { %>
    <div class="empty-state">
      <div class="icon">📦</div>
      <h3>No orders yet</h3>
      <p>You haven't placed any orders. Start by browsing our menu!</p>
      <a href="${pageContext.request.contextPath}/food?action=list" class="btn btn-primary">Browse Menu</a>
    </div>
  <% } else {
       for (Order order : orders) {
         String statusClass = "badge-pending";
         if ("CONFIRMED".equals(order.getStatus()))  statusClass = "badge-confirmed";
         if ("DELIVERED".equals(order.getStatus()))  statusClass = "badge-delivered";
         if ("CANCELLED".equals(order.getStatus()))  statusClass = "badge-cancelled";
  %>
    <div class="order-card">
      <div class="order-card-header">
        <div class="order-id">
          Order <strong>#<%=order.getId()%></strong>
        </div>
        <span class="badge <%=statusClass%>"><%=order.getStatus()%></span>
        <div style="color:var(--text-muted); font-size:0.82rem;">
          🕐 <%=order.getOrderDate() != null ? order.getOrderDate().toString().substring(0,16) : "N/A"%>
        </div>
        <strong style="color:var(--accent);">₹<%=String.format("%.2f", order.getTotalAmount())%></strong>
      </div>
      <div class="order-card-body">
        <p style="font-size:0.85rem; color:var(--text-muted); margin:0;">
          📍 Delivery: <%=order.getDeliveryAddress()%>
        </p>
      </div>
    </div>
  <% }
     } %>

</main>

<footer class="footer"><p>© 2024 <span>FoodApp</span></p></footer>
<script src="${pageContext.request.contextPath}/js/script.js"></script>
</body>
</html>

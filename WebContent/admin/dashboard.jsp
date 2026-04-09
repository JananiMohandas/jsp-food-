<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"
         import="model.User" %>
<%
  // Admin guard
  if (session.getAttribute("loggedUser") == null || !"ADMIN".equals(session.getAttribute("userRole"))) {
    response.sendRedirect(request.getContextPath() + "/login.jsp");
    return;
  }
  User admin = (User) session.getAttribute("loggedUser");

  // Quick stats from DAO (not injected via servlet here — shown directly for simplicity)
  dao.UserDAO userDAO   = new dao.UserDAO();
  dao.FoodDAO foodDAO   = new dao.FoodDAO();
  dao.OrderDAO orderDAO = new dao.OrderDAO();

  int totalUsers  = userDAO.getAllUsers().size();
  int totalFoods  = foodDAO.getAllFoodsAdmin().size();
  int totalOrders = orderDAO.getAllOrders().size();
%>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8"/>
  <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
  <title>Admin Dashboard — FoodApp</title>
  <link rel="preconnect" href="https://fonts.googleapis.com"/>
  <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;500;600;700;800&display=swap" rel="stylesheet"/>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css"/>
</head>
<body>

<!-- ═══ NAVBAR ═════════════════════════════════════════════════ -->
<nav class="navbar">
  <div class="navbar-inner">
    <a href="${pageContext.request.contextPath}/index.jsp" class="navbar-brand">🍕 Food<span>App</span> <span style="font-size:0.65rem;color:var(--accent);background:rgba(255,107,53,0.15);padding:0.1rem 0.4rem;border-radius:4px;margin-left:0.5rem;vertical-align:middle;">ADMIN</span></a>
    <div class="navbar-links">
      <a href="${pageContext.request.contextPath}/food?action=list">View Menu</a>
      <a href="${pageContext.request.contextPath}/user?action=profile">Profile</a>
      <a href="${pageContext.request.contextPath}/user?action=logout" class="btn-nav">Logout</a>
    </div>
  </div>
</nav>

<div class="admin-layout">

  <!-- ═══ SIDEBAR ══════════════════════════════════════════════ -->
  <aside class="admin-sidebar">
    <h4>Navigation</h4>
    <a href="${pageContext.request.contextPath}/admin/dashboard.jsp" class="sidebar-link active">
      📊 Dashboard
    </a>
    <a href="${pageContext.request.contextPath}/admin/manage-food.jsp" class="sidebar-link">
      🍔 Manage Foods
    </a>
    <a href="${pageContext.request.contextPath}/order?action=allOrders" class="sidebar-link">
      📦 Manage Orders
    </a>
    <hr style="border-color:var(--border-light); margin:1rem 0;"/>
    <a href="${pageContext.request.contextPath}/food?action=list" class="sidebar-link">
      👁️ View Public Menu
    </a>
    <a href="${pageContext.request.contextPath}/user?action=logout" class="sidebar-link" style="color:var(--danger);">
      🚪 Logout
    </a>
  </aside>

  <!-- ═══ MAIN CONTENT ══════════════════════════════════════════ -->
  <main class="admin-content">
    <div style="margin-bottom:2rem;">
      <div class="section-label">Overview</div>
      <h2>Welcome back, <%=admin.getName()%> 👋</h2>
      <p>Here's what's happening with your restaurant today.</p>
    </div>

    <!-- Stat Cards -->
    <div class="grid-4" style="margin-bottom:2rem;">
      <div class="stat-card fade-in">
        <div class="stat-icon orange">👥</div>
        <div class="stat-value"><%=totalUsers%></div>
        <div class="stat-label">Registered Users</div>
      </div>
      <div class="stat-card fade-in delay-1">
        <div class="stat-icon green">🍔</div>
        <div class="stat-value"><%=totalFoods%></div>
        <div class="stat-label">Food Items</div>
      </div>
      <div class="stat-card fade-in delay-2">
        <div class="stat-icon blue">📦</div>
        <div class="stat-value"><%=totalOrders%></div>
        <div class="stat-label">Total Orders</div>
      </div>
      <div class="stat-card fade-in delay-3">
        <div class="stat-icon red">⚡</div>
        <div class="stat-value">4</div>
        <div class="stat-label">Categories</div>
      </div>
    </div>

    <!-- Quick Actions -->
    <div style="margin-bottom:2rem;">
      <h3 style="margin-bottom:1rem;">Quick Actions</h3>
      <div style="display:flex; gap:1rem; flex-wrap:wrap;">
        <a href="${pageContext.request.contextPath}/admin/manage-food.jsp" class="btn btn-primary">+ Add Food Item</a>
        <a href="${pageContext.request.contextPath}/order?action=allOrders" class="btn btn-outline">📦 View All Orders</a>
        <a href="${pageContext.request.contextPath}/food?action=list" class="btn btn-outline">👁️ Preview Menu</a>
      </div>
    </div>

    <!-- Recent Orders -->
    <div>
      <h3 style="margin-bottom:1rem;">Recent Orders</h3>
      <div class="table-wrapper">
        <table>
          <thead>
            <tr>
              <th>Order ID</th>
              <th>User ID</th>
              <th>Total</th>
              <th>Status</th>
              <th>Date</th>
              <th>Action</th>
            </tr>
          </thead>
          <tbody>
            <%
              java.util.List<model.Order> recentOrders = orderDAO.getAllOrders();
              int displayed = 0;
              for (model.Order ord : recentOrders) {
                if (displayed >= 5) break;
                String statusClass = "badge-pending";
                if ("CONFIRMED".equals(ord.getStatus()))  statusClass = "badge-confirmed";
                if ("DELIVERED".equals(ord.getStatus()))  statusClass = "badge-delivered";
                if ("CANCELLED".equals(ord.getStatus()))  statusClass = "badge-cancelled";
            %>
            <tr>
              <td><strong>#<%=ord.getId()%></strong></td>
              <td>User #<%=ord.getUserId()%></td>
              <td style="color:var(--accent);">₹<%=String.format("%.2f", ord.getTotalAmount())%></td>
              <td><span class="badge <%=statusClass%>"><%=ord.getStatus()%></span></td>
              <td><%=ord.getOrderDate() != null ? ord.getOrderDate().toString().substring(0,10) : "N/A"%></td>
              <td><a href="${pageContext.request.contextPath}/order?action=allOrders" class="btn btn-outline btn-sm">Manage</a></td>
            </tr>
            <% displayed++; } %>
          </tbody>
        </table>
      </div>
    </div>
  </main>
</div>

<script src="${pageContext.request.contextPath}/js/script.js"></script>
</body>
</html>

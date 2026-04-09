<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"
         import="java.util.List, model.Order" %>
<%
  if (session.getAttribute("loggedUser") == null || !"ADMIN".equals(session.getAttribute("userRole"))) {
    response.sendRedirect(request.getContextPath() + "/login.jsp");
    return;
  }
  List<Order> orders = (List<Order>) request.getAttribute("orders");
  if (orders == null) orders = new dao.OrderDAO().getAllOrders();

  String msg = request.getParameter("msg");
%>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8"/>
  <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
  <title>Manage Orders — FoodApp Admin</title>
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
      <a href="${pageContext.request.contextPath}/admin/dashboard.jsp">Dashboard</a>
      <a href="${pageContext.request.contextPath}/user?action=logout" class="btn-nav">Logout</a>
    </div>
  </div>
</nav>

<div class="admin-layout">

  <!-- ═══ SIDEBAR ══════════════════════════════════════════════ -->
  <aside class="admin-sidebar">
    <h4>Navigation</h4>
    <a href="${pageContext.request.contextPath}/admin/dashboard.jsp" class="sidebar-link">📊 Dashboard</a>
    <a href="${pageContext.request.contextPath}/admin/manage-food.jsp" class="sidebar-link">🍔 Manage Foods</a>
    <a href="${pageContext.request.contextPath}/order?action=allOrders" class="sidebar-link active">📦 Manage Orders</a>
    <hr style="border-color:var(--border-light); margin:1rem 0;"/>
    <a href="${pageContext.request.contextPath}/food?action=list" class="sidebar-link">👁️ View Menu</a>
    <a href="${pageContext.request.contextPath}/user?action=logout" class="sidebar-link" style="color:var(--danger);">🚪 Logout</a>
  </aside>

  <!-- ═══ MAIN ══════════════════════════════════════════════════ -->
  <main class="admin-content">

    <h2 style="margin-bottom:1.5rem;">📦 All Orders (<%=orders.size()%>)</h2>

    <!-- Flash -->
    <% if ("statusUpdated".equals(msg)) { %>
      <div class="alert alert-success">✅ Order status updated!</div>
    <% } %>

    <% if (orders.isEmpty()) { %>
      <div class="empty-state">
        <div class="icon">📦</div>
        <h3>No orders yet</h3>
        <p>Orders will appear here once customers start placing them.</p>
      </div>
    <% } else { %>

    <div class="table-wrapper">
      <table>
        <thead>
          <tr>
            <th>Order #</th>
            <th>User ID</th>
            <th>Delivery Address</th>
            <th>Total</th>
            <th>Status</th>
            <th>Date</th>
            <th>Update Status</th>
          </tr>
        </thead>
        <tbody>
          <% for (Order order : orders) {
               String statusClass = "badge-pending";
               if ("CONFIRMED".equals(order.getStatus()))  statusClass = "badge-confirmed";
               if ("DELIVERED".equals(order.getStatus()))  statusClass = "badge-delivered";
               if ("CANCELLED".equals(order.getStatus()))  statusClass = "badge-cancelled";
          %>
          <tr>
            <td><strong>#<%=order.getId()%></strong></td>
            <td>User #<%=order.getUserId()%></td>
            <td style="max-width:180px; font-size:0.82rem; color:var(--text-muted);"><%=order.getDeliveryAddress()%></td>
            <td style="color:var(--accent); font-weight:700;">₹<%=String.format("%.2f", order.getTotalAmount())%></td>
            <td><span class="badge <%=statusClass%>"><%=order.getStatus()%></span></td>
            <td style="font-size:0.82rem; color:var(--text-muted);">
              <%=order.getOrderDate() != null ? order.getOrderDate().toString().substring(0,16) : "N/A"%>
            </td>
            <td>
              <form method="POST" action="${pageContext.request.contextPath}/order" style="display:flex; gap:0.4rem;">
                <input type="hidden" name="action"  value="updateStatus"/>
                <input type="hidden" name="orderId" value="<%=order.getId()%>"/>
                <select name="status" class="form-control" style="padding:0.3rem 0.5rem; font-size:0.82rem; border-radius:6px;">
                  <option value="PENDING"   <%="PENDING".equals(order.getStatus())   ? "selected":""%>>Pending</option>
                  <option value="CONFIRMED" <%="CONFIRMED".equals(order.getStatus()) ? "selected":""%>>Confirmed</option>
                  <option value="DELIVERED" <%="DELIVERED".equals(order.getStatus()) ? "selected":""%>>Delivered</option>
                  <option value="CANCELLED" <%="CANCELLED".equals(order.getStatus()) ? "selected":""%>>Cancelled</option>
                </select>
                <button type="submit" class="btn btn-success btn-sm">✓</button>
              </form>
            </td>
          </tr>
          <% } %>
        </tbody>
      </table>
    </div>
    <% } %>

  </main>
</div>

<script src="${pageContext.request.contextPath}/js/script.js"></script>
</body>
</html>

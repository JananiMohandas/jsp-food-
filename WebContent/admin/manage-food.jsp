<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"
         import="java.util.List, model.Food" %>
<%
  if (session.getAttribute("loggedUser") == null || !"ADMIN".equals(session.getAttribute("userRole"))) {
    response.sendRedirect(request.getContextPath() + "/login.jsp");
    return;
  }

  // Get food list — either injected by FoodServlet or load directly
  List<Food> foods = (List<Food>) request.getAttribute("foods");
  if (foods == null) {
    foods = new dao.FoodDAO().getAllFoodsAdmin();
  }

  // If editing, this will be non-null (injected by FoodServlet?action=edit)
  Food editFood = (Food) request.getAttribute("editFood");

  String msg   = request.getParameter("msg");
  String error = request.getParameter("error");
%>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8"/>
  <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
  <title>Manage Foods — FoodApp Admin</title>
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
    <a href="${pageContext.request.contextPath}/admin/manage-food.jsp" class="sidebar-link active">🍔 Manage Foods</a>
    <a href="${pageContext.request.contextPath}/order?action=allOrders" class="sidebar-link">📦 Manage Orders</a>
    <hr style="border-color:var(--border-light); margin:1rem 0;"/>
    <a href="${pageContext.request.contextPath}/food?action=list" class="sidebar-link">👁️ View Menu</a>
    <a href="${pageContext.request.contextPath}/user?action=logout" class="sidebar-link" style="color:var(--danger);">🚪 Logout</a>
  </aside>

  <!-- ═══ MAIN ══════════════════════════════════════════════════ -->
  <main class="admin-content">

    <h2 style="margin-bottom:1.5rem;">🍔 Manage Food Items</h2>

    <!-- Flash messages -->
    <% if ("added".equals(msg)) { %>   <div class="alert alert-success">✅ Food item added!</div>   <% } %>
    <% if ("updated".equals(msg)) { %> <div class="alert alert-success">✅ Food item updated!</div> <% } %>
    <% if ("deleted".equals(msg)) { %> <div class="alert alert-success">🗑️ Food item deleted.</div> <% } %>
    <% if (error != null) { %>         <div class="alert alert-danger">❌ An error occurred: <%=error%></div> <% } %>

    <!-- ── Add / Edit Form ── -->
    <div class="card" style="padding:2rem; margin-bottom:2rem;">
      <h3 style="margin-bottom:1.5rem;"><%=editFood != null ? "✏️ Edit Food Item" : "➕ Add New Food Item"%></h3>

      <form method="POST" action="${pageContext.request.contextPath}/food">
        <input type="hidden" name="action" value="<%=editFood != null ? "update" : "add"%>"/>
        <% if (editFood != null) { %>
          <input type="hidden" name="foodId" value="<%=editFood.getId()%>"/>
        <% } %>

        <div class="form-row">
          <div class="form-group">
            <label class="form-label">Food Name *</label>
            <input type="text" name="name" class="form-control" required
                   value="<%=editFood != null ? editFood.getName() : ""%>"
                   placeholder="e.g. Chicken Burger"/>
          </div>
          <div class="form-group">
            <label class="form-label">Category *</label>
            <select name="category" class="form-control" required>
              <option value="">-- Select Category --</option>
              <%
                String[] cats = {"Starters", "Main Course", "Fast Food", "Pizza", "Desserts", "Drinks"};
                for (String cat : cats) {
                  boolean selected = editFood != null && cat.equals(editFood.getCategory());
              %>
              <option value="<%=cat%>" <%=selected ? "selected" : ""%>><%=cat%></option>
              <% } %>
            </select>
          </div>
        </div>

        <div class="form-group">
          <label class="form-label">Description</label>
          <input type="text" name="description" class="form-control"
                 value="<%=editFood != null ? editFood.getDescription() : ""%>"
                 placeholder="Brief description of the dish"/>
        </div>

        <div class="form-row">
          <div class="form-group">
            <label class="form-label">Price (₹) *</label>
            <input type="number" name="price" class="form-control" step="0.01" min="0" required
                   value="<%=editFood != null ? editFood.getPrice() : ""%>"
                   placeholder="e.g. 199.00"/>
          </div>
          <div class="form-group">
            <label class="form-label">Image URL</label>
            <input type="text" name="imageUrl" class="form-control"
                   value="<%=editFood != null ? editFood.getImageUrl() : ""%>"
                   placeholder="images/burger.jpg"/>
          </div>
        </div>

        <div class="form-group" style="display:flex; align-items:center; gap:0.75rem;">
          <input type="checkbox" name="available" id="available" value="on"
                 <%=editFood == null || editFood.isAvailable() ? "checked" : ""%>
                 style="width:18px; height:18px; accent-color:var(--accent);"/>
          <label for="available" class="form-label" style="margin:0;">Available on menu</label>
        </div>

        <div style="display:flex; gap:1rem;">
          <button type="submit" class="btn btn-primary">
            <%=editFood != null ? "💾 Save Changes" : "➕ Add Food Item"%>
          </button>
          <% if (editFood != null) { %>
            <a href="${pageContext.request.contextPath}/admin/manage-food.jsp" class="btn btn-outline">Cancel</a>
          <% } %>
        </div>
      </form>
    </div>

    <!-- ── Food Items Table ── -->
    <h3 style="margin-bottom:1rem;">All Food Items (<%=foods.size()%>)</h3>

    <div class="table-wrapper">
      <table>
        <thead>
          <tr>
            <th>#</th>
            <th>Name</th>
            <th>Category</th>
            <th>Price</th>
            <th>Status</th>
            <th>Actions</th>
          </tr>
        </thead>
        <tbody>
          <% if (foods.isEmpty()) { %>
          <tr><td colspan="6" style="text-align:center; color:var(--text-muted); padding:2rem;">No food items added yet.</td></tr>
          <% } else {
               for (Food food : foods) { %>
          <tr>
            <td><strong>#<%=food.getId()%></strong></td>
            <td><strong><%=food.getName()%></strong><br/><small style="color:var(--text-muted);"><%=food.getDescription()%></small></td>
            <td><span class="badge badge-user"><%=food.getCategory()%></span></td>
            <td style="color:var(--accent); font-weight:700;">₹<%=String.format("%.2f", food.getPrice())%></td>
            <td>
              <span class="badge <%=food.isAvailable() ? "badge-delivered" : "badge-cancelled"%>">
                <%=food.isAvailable() ? "Available" : "Hidden"%>
              </span>
            </td>
            <td style="display:flex; gap:0.5rem; flex-wrap:wrap;">
              <a href="${pageContext.request.contextPath}/food?action=edit&id=<%=food.getId()%>"
                 class="btn btn-outline btn-sm">✏️ Edit</a>
              <a href="${pageContext.request.contextPath}/food?action=delete&id=<%=food.getId()%>"
                 class="btn btn-danger btn-sm delete-food-btn">🗑️ Delete</a>
            </td>
          </tr>
          <% } } %>
        </tbody>
      </table>
    </div>

  </main>
</div>

<script src="${pageContext.request.contextPath}/js/script.js"></script>
</body>
</html>

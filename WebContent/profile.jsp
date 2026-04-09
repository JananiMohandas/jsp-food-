<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"
         import="model.User" %>
<%
  if (session.getAttribute("loggedUser") == null) {
    response.sendRedirect(request.getContextPath() + "/login.jsp");
    return;
  }
  User user = (User) session.getAttribute("loggedUser");
  String msg   = request.getParameter("msg");
  String error = request.getParameter("error");
%>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8"/>
  <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
  <title>My Profile — FoodApp</title>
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
      <a href="${pageContext.request.contextPath}/order?action=myOrders">My Orders</a>
      <a href="${pageContext.request.contextPath}/user?action=profile" class="active">Profile</a>
      <a href="${pageContext.request.contextPath}/user?action=logout" class="btn-nav">Logout</a>
    </div>
  </div>
</nav>

<!-- ═══ PAGE HEADER ════════════════════════════════════════════ -->
<div class="page-header">
  <div class="container">
    <div>
      <div class="section-label">Account</div>
      <h1>👤 My Profile</h1>
    </div>
  </div>
</div>

<main class="container">

  <!-- Flash messages -->
  <% if ("updated".equals(msg)) { %>
    <div class="alert alert-success">✅ Profile updated successfully!</div>
  <% } %>
  <% if ("failed".equals(error)) { %>
    <div class="alert alert-danger">❌ Failed to update profile. Please try again.</div>
  <% } %>
  <% if ("deleteFailed".equals(error)) { %>
    <div class="alert alert-danger">❌ Could not delete account.</div>
  <% } %>

  <div class="profile-layout">

    <!-- ── Left: Profile Card ── -->
    <div>
      <div class="profile-card fade-in">
        <div class="profile-avatar">
          <%=user.getName().substring(0,1).toUpperCase()%>
        </div>
        <div class="profile-name"><%=user.getName()%></div>
        <div class="profile-email"><%=user.getEmail()%></div>
        <span class="badge <%="ADMIN".equals(user.getRole()) ? "badge-admin" : "badge-user"%>">
          <%=user.getRole()%>
        </span>
        <hr style="border-color:var(--border-light); margin:1.5rem 0;"/>
        <p style="font-size:0.85rem; color:var(--text-muted); text-align:left;">
          📞 <%=user.getPhone()%><br/>
          📍 <%=user.getAddress()%>
        </p>
        <a href="${pageContext.request.contextPath}/order?action=myOrders"
           class="btn btn-outline btn-w100 mt-2">📦 My Orders</a>
      </div>

      <!-- Danger Zone -->
      <div class="card mt-2" style="padding:1.5rem; border-color:rgba(231,76,60,0.2);">
        <h4 style="color:var(--danger); margin-bottom:0.5rem;">⚠️ Danger Zone</h4>
        <p style="font-size:0.85rem; color:var(--text-muted); margin-bottom:1rem;">
          Permanently delete your account. This action cannot be undone.
        </p>
        <a id="deleteAccountBtn"
           href="${pageContext.request.contextPath}/user?action=delete"
           class="btn btn-danger btn-w100">🗑️ Delete My Account</a>
      </div>
    </div>

    <!-- ── Right: Edit Form ── -->
    <div class="card fade-in" style="padding:2rem; height:fit-content;">
      <h3 style="margin-bottom:1.5rem;">✏️ Edit Profile</h3>

      <form method="POST" action="${pageContext.request.contextPath}/user">
        <input type="hidden" name="action" value="update"/>

        <div class="form-group">
          <label class="form-label">Full Name</label>
          <input type="text" name="name" class="form-control" value="<%=user.getName()%>" required/>
        </div>

        <div class="form-group">
          <label class="form-label">Email Address</label>
          <input type="email" class="form-control" value="<%=user.getEmail()%>" disabled
                 title="Email cannot be changed"/>
          <small style="color:var(--text-muted); font-size:0.78rem;">Email address cannot be changed.</small>
        </div>

        <div class="form-group">
          <label class="form-label">Phone Number</label>
          <input type="tel" name="phone" class="form-control" value="<%=user.getPhone()%>" required maxlength="10"/>
        </div>

        <div class="form-group">
          <label class="form-label">Delivery Address</label>
          <input type="text" name="address" class="form-control" value="<%=user.getAddress()%>" required/>
        </div>

        <div class="form-group">
          <label class="form-label">New Password <small style="font-weight:400;color:var(--text-muted);">(leave blank to keep current)</small></label>
          <input type="password" name="password" class="form-control" placeholder="Enter new password"/>
        </div>

        <button type="submit" class="btn btn-primary">Save Changes</button>
      </form>
    </div>

  </div>
</main>

<footer class="footer" style="margin-top:2rem;"><p>© 2024 <span>FoodApp</span></p></footer>
<script src="${pageContext.request.contextPath}/js/script.js"></script>
</body>
</html>

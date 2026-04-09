<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8"/>
  <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
  <title>Login — FoodApp</title>
  <meta name="description" content="Login to your FoodApp account to order food online."/>
  <link rel="preconnect" href="https://fonts.googleapis.com"/>
  <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;500;600;700;800&display=swap" rel="stylesheet"/>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css"/>
</head>
<body>

<div class="auth-wrapper">
  <div class="auth-card fade-in">

    <!-- Logo -->
    <div class="auth-logo">
      <a href="${pageContext.request.contextPath}/index.jsp" style="text-decoration:none;">
        <h2>🍕 Food<span>App</span></h2>
      </a>
      <p>Welcome back! Sign in to continue</p>
    </div>

    <!-- Flash messages -->
    <% String msg   = request.getParameter("msg");
       String error = request.getParameter("error"); %>
    <% if ("registered".equals(msg)) { %>
      <div class="alert alert-success">✅ Account created! Please log in.</div>
    <% } %>
    <% if ("loggedOut".equals(msg)) { %>
      <div class="alert alert-info">👋 You have been logged out.</div>
    <% } %>
    <% if ("invalid".equals(error)) { %>
      <div class="alert alert-danger">❌ Invalid email or password. Try again.</div>
    <% } %>

    <!-- Login Form -->
    <form id="loginForm" method="POST" action="${pageContext.request.contextPath}/user">
      <input type="hidden" name="action" value="login"/>

      <div class="form-group">
        <label class="form-label" for="email">Email Address</label>
        <input type="email" id="email" name="email" class="form-control"
               placeholder="you@example.com" required autocomplete="email"/>
      </div>

      <div class="form-group">
        <label class="form-label" for="password">Password</label>
        <input type="password" id="password" name="password" class="form-control"
               placeholder="••••••••" required autocomplete="current-password"/>
      </div>

      <button type="submit" class="btn btn-primary btn-w100 mt-2">Login →</button>
    </form>

    <p class="text-center mt-2" style="font-size:0.88rem; color:var(--text-muted);">
      Don't have an account?
      <a href="${pageContext.request.contextPath}/signup.jsp">Create one here</a>
    </p>
  </div>
</div>

<script src="${pageContext.request.contextPath}/js/script.js"></script>
</body>
</html>

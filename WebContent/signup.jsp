<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8"/>
  <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
  <title>Sign Up — FoodApp</title>
  <meta name="description" content="Create a FoodApp account and start ordering your favourite food online."/>
  <link rel="preconnect" href="https://fonts.googleapis.com"/>
  <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;500;600;700;800&display=swap" rel="stylesheet"/>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css"/>
</head>
<body>

<div class="auth-wrapper">
  <div class="auth-card fade-in" style="max-width:520px;">

    <!-- Logo -->
    <div class="auth-logo">
      <a href="${pageContext.request.contextPath}/index.jsp" style="text-decoration:none;">
        <h2>🍕 Food<span>App</span></h2>
      </a>
      <p>Create your free account in seconds</p>
    </div>

    <!-- Flash messages -->
    <% String error = request.getParameter("error"); %>
    <% if ("exists".equals(error)) { %>
      <div class="alert alert-danger">❌ An account with this email already exists.</div>
    <% } %>

    <!-- Registration Form -->
    <form id="signupForm" method="POST" action="${pageContext.request.contextPath}/user">
      <input type="hidden" name="action" value="register"/>

      <div class="form-row">
        <div class="form-group">
          <label class="form-label" for="name">Full Name</label>
          <input type="text" id="name" name="name" class="form-control"
                 placeholder="John Doe" required/>
        </div>
        <div class="form-group">
          <label class="form-label" for="phone">Phone Number</label>
          <input type="tel" id="phone" name="phone" class="form-control"
                 placeholder="9876543210" required maxlength="10"/>
        </div>
      </div>

      <div class="form-group">
        <label class="form-label" for="email">Email Address</label>
        <input type="email" id="email" name="email" class="form-control"
               placeholder="you@example.com" required autocomplete="email"/>
      </div>

      <div class="form-group">
        <label class="form-label" for="address">Delivery Address</label>
        <input type="text" id="address" name="address" class="form-control"
               placeholder="123 Main Street, City" required/>
      </div>

      <div class="form-row">
        <div class="form-group">
          <label class="form-label" for="password">Password</label>
          <input type="password" id="password" name="password" class="form-control"
                 placeholder="Min 6 characters" required/>
        </div>
        <div class="form-group">
          <label class="form-label" for="confirmPassword">Confirm Password</label>
          <input type="password" id="confirmPassword" name="confirmPassword" class="form-control"
                 placeholder="Repeat password" required/>
        </div>
      </div>

      <button type="submit" class="btn btn-primary btn-w100 mt-2">Create Account 🚀</button>
    </form>

    <p class="text-center mt-2" style="font-size:0.88rem; color:var(--text-muted);">
      Already have an account?
      <a href="${pageContext.request.contextPath}/login.jsp">Sign in here</a>
    </p>
  </div>
</div>

<script src="${pageContext.request.contextPath}/js/script.js"></script>
</body>
</html>

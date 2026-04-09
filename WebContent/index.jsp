<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8"/>
  <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
  <title>FoodApp — Order Delicious Food Online</title>
  <meta name="description" content="Order your favourite food online — fast delivery, amazing taste. Explore our menu today!"/>
  <link rel="preconnect" href="https://fonts.googleapis.com"/>
  <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin/>
  <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;500;600;700;800&display=swap" rel="stylesheet"/>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css"/>
</head>
<body>

<!-- ═══ NAVBAR ═══════════════════════════════════════════════════ -->
<nav class="navbar">
  <div class="navbar-inner">
    <a href="${pageContext.request.contextPath}/index.jsp" class="navbar-brand">🍕 Food<span>App</span></a>
    <div class="navbar-links">
      <a href="${pageContext.request.contextPath}/food?action=list">Menu</a>
      <% if (session.getAttribute("loggedUser") != null) { %>
        <a href="${pageContext.request.contextPath}/order?action=viewCart" class="cart-badge">
          🛒 Cart
        </a>
        <a href="${pageContext.request.contextPath}/order?action=myOrders">My Orders</a>
        <a href="${pageContext.request.contextPath}/user?action=profile">Profile</a>
        <% if ("ADMIN".equals(session.getAttribute("userRole"))) { %>
          <a href="${pageContext.request.contextPath}/admin/dashboard.jsp">Admin</a>
        <% } %>
        <a href="${pageContext.request.contextPath}/user?action=logout" class="btn-nav">Logout</a>
      <% } else { %>
        <a href="${pageContext.request.contextPath}/login.jsp">Login</a>
        <a href="${pageContext.request.contextPath}/signup.jsp" class="btn-nav">Sign Up</a>
      <% } %>
    </div>
  </div>
</nav>

<!-- ═══ HERO ══════════════════════════════════════════════════════ -->
<section class="hero">
  <div class="container">
    <div class="hero-content fade-in">
      <div class="hero-badge">🔥 Fast Delivery &nbsp;|&nbsp; Fresh Food</div>
      <h1>Hungry? <br/> Order <span class="highlight">Delicious</span><br/>Food Online 🍽️</h1>
      <p>Explore hundreds of mouth-watering dishes delivered straight to your door. Fresh ingredients, amazing flavours, lightning-fast delivery.</p>
      <div class="hero-actions">
        <a href="${pageContext.request.contextPath}/food?action=list" class="btn btn-primary btn-lg">🍔 Explore Menu</a>
        <% if (session.getAttribute("loggedUser") == null) { %>
          <a href="${pageContext.request.contextPath}/signup.jsp" class="btn btn-outline btn-lg">Get Started →</a>
        <% } %>
      </div>
      <div class="hero-stats">
        <div class="hero-stat"><h3>500+</h3><p>Menu Items</p></div>
        <div class="hero-stat"><h3>30min</h3><p>Avg Delivery</p></div>
        <div class="hero-stat"><h3>10k+</h3><p>Happy Customers</p></div>
      </div>
    </div>
  </div>
</section>

<!-- ═══ FEATURES ══════════════════════════════════════════════════ -->
<section style="padding: 4rem 0; background: var(--bg-secondary);">
  <div class="container">
    <div class="text-center mb-3">
      <div class="section-label">Why Choose Us</div>
      <h2>The best food experience</h2>
    </div>
    <div class="grid-3">
      <div class="card fade-in delay-1" style="padding:2rem; text-align:center;">
        <div style="font-size:2.5rem; margin-bottom:1rem;">🚀</div>
        <h4>Fast Delivery</h4>
        <p>Your food arrives hot and fresh in under 30 minutes.</p>
      </div>
      <div class="card fade-in delay-2" style="padding:2rem; text-align:center;">
        <div style="font-size:2.5rem; margin-bottom:1rem;">👨‍🍳</div>
        <h4>Expert Chefs</h4>
        <p>Every dish prepared by experienced culinary professionals.</p>
      </div>
      <div class="card fade-in delay-3" style="padding:2rem; text-align:center;">
        <div style="font-size:2.5rem; margin-bottom:1rem;">🌿</div>
        <h4>Fresh Ingredients</h4>
        <p>We source only the freshest, highest-quality ingredients daily.</p>
      </div>
    </div>
  </div>
</section>

<!-- ═══ CTA ════════════════════════════════════════════════════════ -->
<% if (session.getAttribute("loggedUser") == null) { %>
<section style="padding: 4rem 0; background: linear-gradient(135deg, rgba(255,107,53,0.12), rgba(255,60,100,0.06));">
  <div class="container text-center">
    <h2 style="margin-bottom:1rem;">Ready to order?</h2>
    <p style="margin-bottom:2rem;">Sign up in seconds and get access to our full menu.</p>
    <a href="${pageContext.request.contextPath}/signup.jsp" class="btn btn-primary btn-lg">Create Free Account</a>
  </div>
</section>
<% } %>

<!-- ═══ FOOTER ════════════════════════════════════════════════════ -->
<footer class="footer">
  <p>© 2024 <span>FoodApp</span>. Built with ❤️ using JSP, Servlets &amp; MySQL.</p>
</footer>

<script src="${pageContext.request.contextPath}/js/script.js"></script>
</body>
</html>

// ============================================================
//  script.js — FoodApp Client-Side Logic
//  Handles: category filtering, qty controls, form validation,
//           alerts auto-dismiss, cart badge update, animations
// ============================================================

document.addEventListener('DOMContentLoaded', function () {

  // ── 1. Auto-dismiss flash alerts after 4 seconds ──────────
  document.querySelectorAll('.alert').forEach(function (alert) {
    setTimeout(function () {
      alert.style.transition = 'opacity 0.5s ease';
      alert.style.opacity = '0';
      setTimeout(function () { alert.remove(); }, 500);
    }, 4000);
  });

  // ── 2. Category Tab Filtering (client-side) ───────────────
  //  Tabs with data-category="All|Starters|..." filter .food-card elements
  const tabs      = document.querySelectorAll('.category-tab');
  const foodCards = document.querySelectorAll('.food-card');

  tabs.forEach(function (tab) {
    tab.addEventListener('click', function () {
      // Mark active tab
      tabs.forEach(function (t) { t.classList.remove('active'); });
      tab.classList.add('active');

      const selected = tab.dataset.category;

      foodCards.forEach(function (card) {
        if (selected === 'All' || card.dataset.category === selected) {
          card.style.display = '';
          card.style.animation = 'fadeIn 0.3s ease both';
        } else {
          card.style.display = 'none';
        }
      });

      // Show empty state if no cards visible
      const grid = document.getElementById('foodGrid');
      if (grid) {
        const visible = grid.querySelectorAll('.food-card:not([style*="none"])');
        const emptyMsg = document.getElementById('noFoodMsg');
        if (emptyMsg) {
          emptyMsg.style.display = visible.length === 0 ? 'block' : 'none';
        }
      }
    });
  });

  // ── 3. Quantity +/- Buttons in Cart ──────────────────────
  document.querySelectorAll('.qty-btn').forEach(function (btn) {
    btn.addEventListener('click', function () {
      const input = btn.closest('.qty-control').querySelector('.qty-input');
      if (!input) return;

      let val = parseInt(input.value) || 1;

      if (btn.dataset.action === 'inc') {
        input.value = val + 1;
      } else if (btn.dataset.action === 'dec') {
        if (val > 1) input.value = val - 1;
      }

      // Recalculate subtotal inline
      const row = btn.closest('.cart-item');
      if (row) {
        const priceEl    = row.querySelector('[data-price]');
        const subtotalEl = row.querySelector('[data-subtotal]');
        if (priceEl && subtotalEl) {
          const unitPrice = parseFloat(priceEl.dataset.price);
          const newQty    = parseInt(input.value);
          subtotalEl.textContent = '₹' + (unitPrice * newQty).toFixed(2);
          updateGrandTotal();
        }
      }
    });
  });

  // ── 4. Recalculate Grand Total from all subtotals ─────────
  function updateGrandTotal() {
    let total = 0;
    document.querySelectorAll('[data-subtotal]').forEach(function (el) {
      const val = parseFloat(el.textContent.replace('₹', '')) || 0;
      total += val;
    });
    const totalEl = document.getElementById('grandTotal');
    if (totalEl) totalEl.textContent = '₹' + total.toFixed(2);
  }

  // ── 5. Signup Form Validation ─────────────────────────────
  const signupForm = document.getElementById('signupForm');
  if (signupForm) {
    signupForm.addEventListener('submit', function (e) {
      const pwd    = document.getElementById('password');
      const pwdCnf = document.getElementById('confirmPassword');

      clearErrors();

      let valid = true;

      if (pwd && pwdCnf && pwd.value !== pwdCnf.value) {
        showError(pwdCnf, 'Passwords do not match');
        valid = false;
      }

      if (pwd && pwd.value.length < 6) {
        showError(pwd, 'Password must be at least 6 characters');
        valid = false;
      }

      const phone = document.getElementById('phone');
      if (phone && !/^\d{10}$/.test(phone.value.trim())) {
        showError(phone, 'Enter a valid 10-digit phone number');
        valid = false;
      }

      if (!valid) e.preventDefault();
    });
  }

  // ── 6. Login Form Validation ──────────────────────────────
  const loginForm = document.getElementById('loginForm');
  if (loginForm) {
    loginForm.addEventListener('submit', function (e) {
      clearErrors();
      const email = document.getElementById('email');
      const pwd   = document.getElementById('password');
      let valid = true;

      if (email && !email.value.includes('@')) {
        showError(email, 'Enter a valid email address');
        valid = false;
      }

      if (pwd && pwd.value.trim() === '') {
        showError(pwd, 'Password is required');
        valid = false;
      }

      if (!valid) e.preventDefault();
    });
  }

  // ── 7. Confirm before deleting account ───────────────────
  const deleteBtn = document.getElementById('deleteAccountBtn');
  if (deleteBtn) {
    deleteBtn.addEventListener('click', function (e) {
      if (!confirm('⚠️ Are you sure you want to delete your account? This cannot be undone.')) {
        e.preventDefault();
      }
    });
  }

  // ── 8. Confirm before deleting food item (Admin) ─────────
  document.querySelectorAll('.delete-food-btn').forEach(function (btn) {
    btn.addEventListener('click', function (e) {
      if (!confirm('Delete this food item?')) {
        e.preventDefault();
      }
    });
  });

  // ── 9. Scroll-triggered fade-in for cards ────────────────
  const observer = new IntersectionObserver(function (entries) {
    entries.forEach(function (entry) {
      if (entry.isIntersecting) {
        entry.target.classList.add('fade-in');
        observer.unobserve(entry.target);
      }
    });
  }, { threshold: 0.1 });

  document.querySelectorAll('.card, .stat-card, .order-card').forEach(function (el) {
    observer.observe(el);
  });

  // ── 10. Update cart count badge in navbar ─────────────────
  //  The server renders a hidden span#cartCount with the count.
  const cartCount = document.getElementById('cartCount');
  if (cartCount) {
    const badge = document.querySelector('.cart-count');
    if (badge) {
      const n = parseInt(cartCount.textContent) || 0;
      badge.textContent = n;
      badge.style.display = n > 0 ? 'inline-flex' : 'none';
    }
  }

  // ── 11. Add-to-cart button pulse animation ────────────────
  document.querySelectorAll('.btn-add-cart').forEach(function (btn) {
    btn.addEventListener('click', function () {
      btn.textContent = '✓ Adding…';
      btn.style.background = 'var(--success)';
      // Form will submit and redirect; this gives visual feedback
    });
  });

  // ── HELPERS ───────────────────────────────────────────────
  function showError(input, msg) {
    input.style.borderColor = 'var(--danger)';
    const err = document.createElement('span');
    err.className = 'field-error';
    err.textContent = msg;
    err.style.cssText = 'color:var(--danger);font-size:0.78rem;margin-top:0.25rem;display:block;';
    input.insertAdjacentElement('afterend', err);
  }

  function clearErrors() {
    document.querySelectorAll('.field-error').forEach(function (el) { el.remove(); });
    document.querySelectorAll('.form-control').forEach(function (el) {
      el.style.borderColor = '';
    });
  }

});

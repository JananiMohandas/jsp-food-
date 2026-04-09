package controller;

import dao.UserDAO;
import model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;

/**
 * UserServlet.java — Controller for all user-related HTTP requests.
 *
 * URL pattern: /user  (mapped in web.xml too)
 *
 * Action parameter (request.getParameter("action")) decides what to do:
 *  → "register"  : POST — create a new account
 *  → "login"     : POST — authenticate and start session
 *  → "update"    : POST — edit profile
 *  → "delete"    : GET  — delete account and logout
 *  → "logout"    : GET  — invalidate session
 *
 * MVC Flow:
 *   Browser → UserServlet (Controller) → UserDAO (Model) → JSP page (View)
 */
@WebServlet("/user")
public class UserServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private final UserDAO userDAO = new UserDAO();

    // ─────────────────────────────────────────────────────────────────────────
    // GET requests
    // ─────────────────────────────────────────────────────────────────────────
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String action = req.getParameter("action");
        if (action == null) action = "";

        switch (action) {
            case "logout":
                handleLogout(req, resp);
                break;

            case "delete":
                handleDelete(req, resp);
                break;

            case "profile":
                showProfile(req, resp);
                break;

            default:
                resp.sendRedirect(req.getContextPath() + "/login.jsp");
        }
    }

    // ─────────────────────────────────────────────────────────────────────────
    // POST requests
    // ─────────────────────────────────────────────────────────────────────────
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        req.setCharacterEncoding("UTF-8");      // handle non-ASCII input
        String action = req.getParameter("action");
        if (action == null) action = "";

        switch (action) {
            case "register":
                handleRegister(req, resp);
                break;

            case "login":
                handleLogin(req, resp);
                break;

            case "update":
                handleUpdate(req, resp);
                break;

            default:
                resp.sendRedirect(req.getContextPath() + "/login.jsp");
        }
    }

    // ─────────────────────────────────────────────────────────────────────────
    // REGISTER
    // ─────────────────────────────────────────────────────────────────────────
    private void handleRegister(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        // 1. Read form fields
        User user = new User();
        user.setName(req.getParameter("name"));
        user.setEmail(req.getParameter("email"));
        user.setPhone(req.getParameter("phone"));
        user.setPassword(req.getParameter("password"));
        user.setAddress(req.getParameter("address"));

        // 2. Delegate to DAO
        boolean success = userDAO.registerUser(user);

        // 3. Redirect with result message
        if (success) {
            resp.sendRedirect(req.getContextPath() + "/login.jsp?msg=registered");
        } else {
            resp.sendRedirect(req.getContextPath() + "/signup.jsp?error=exists");
        }
    }

    // ─────────────────────────────────────────────────────────────────────────
    // LOGIN
    // ─────────────────────────────────────────────────────────────────────────
    private void handleLogin(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String email    = req.getParameter("email");
        String password = req.getParameter("password");

        User user = userDAO.loginUser(email, password);

        if (user != null) {
            // Save user in session so JSP pages can access it
            HttpSession session = req.getSession();
            session.setAttribute("loggedUser", user);
            session.setAttribute("userId",     user.getId());
            session.setAttribute("userRole",   user.getRole());

            // Role-based redirect
            if ("ADMIN".equals(user.getRole())) {
                resp.sendRedirect(req.getContextPath() + "/admin/dashboard.jsp");
            } else {
                resp.sendRedirect(req.getContextPath() + "/menu.jsp");
            }
        } else {
            resp.sendRedirect(req.getContextPath() + "/login.jsp?error=invalid");
        }
    }

    // ─────────────────────────────────────────────────────────────────────────
    // UPDATE PROFILE
    // ─────────────────────────────────────────────────────────────────────────
    private void handleUpdate(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("loggedUser") == null) {
            resp.sendRedirect(req.getContextPath() + "/login.jsp");
            return;
        }

        User loggedUser = (User) session.getAttribute("loggedUser");

        User updated = new User();
        updated.setId(loggedUser.getId());
        updated.setName(req.getParameter("name"));
        updated.setPhone(req.getParameter("phone"));
        updated.setAddress(req.getParameter("address"));
        updated.setPassword(req.getParameter("password"));

        boolean success = userDAO.updateUser(updated);

        if (success) {
            // Refresh session with updated data
            updated.setEmail(loggedUser.getEmail());
            updated.setRole(loggedUser.getRole());
            session.setAttribute("loggedUser", updated);
            resp.sendRedirect(req.getContextPath() + "/profile.jsp?msg=updated");
        } else {
            resp.sendRedirect(req.getContextPath() + "/profile.jsp?error=failed");
        }
    }

    // ─────────────────────────────────────────────────────────────────────────
    // DELETE ACCOUNT
    // ─────────────────────────────────────────────────────────────────────────
    private void handleDelete(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("loggedUser") == null) {
            resp.sendRedirect(req.getContextPath() + "/login.jsp");
            return;
        }

        User loggedUser = (User) session.getAttribute("loggedUser");
        boolean deleted = userDAO.deleteUser(loggedUser.getId());

        // Always log out after account deletion
        session.invalidate();

        if (deleted) {
            resp.sendRedirect(req.getContextPath() + "/index.jsp?msg=deleted");
        } else {
            resp.sendRedirect(req.getContextPath() + "/profile.jsp?error=deleteFailed");
        }
    }

    // ─────────────────────────────────────────────────────────────────────────
    // SHOW PROFILE
    // ─────────────────────────────────────────────────────────────────────────
    private void showProfile(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("loggedUser") == null) {
            resp.sendRedirect(req.getContextPath() + "/login.jsp");
            return;
        }
        req.getRequestDispatcher("/profile.jsp").forward(req, resp);
    }

    // ─────────────────────────────────────────────────────────────────────────
    // LOGOUT
    // ─────────────────────────────────────────────────────────────────────────
    private void handleLogout(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);
        if (session != null) {
            session.invalidate();   // destroys all session attributes
        }
        resp.sendRedirect(req.getContextPath() + "/index.jsp?msg=loggedOut");
    }
}

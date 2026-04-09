package controller;

import dao.FoodDAO;
import model.Food;
import model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.util.List;

/**
 * FoodServlet.java — Controller for food-related HTTP requests.
 *
 * URL pattern: /food
 *
 * Actions:
 *  → "list"    : GET  — load all foods and forward to menu.jsp
 *  → "add"     : POST — admin adds food item
 *  → "edit"    : GET  — load food for editing (admin)
 *  → "update"  : POST — admin saves edited food
 *  → "delete"  : GET  — admin deletes food
 *  → "category": GET  — filter by category
 */
@WebServlet("/food")
public class FoodServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private final FoodDAO foodDAO = new FoodDAO();

    // ─────────────────────────────────────────────────────────────────────────
    // GET
    // ─────────────────────────────────────────────────────────────────────────
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String action = req.getParameter("action");
        if (action == null) action = "list";

        switch (action) {
            case "list":
                listFoods(req, resp);
                break;
            case "edit":
                showEditForm(req, resp);
                break;
            case "delete":
                deleteFood(req, resp);
                break;
            case "category":
                filterByCategory(req, resp);
                break;
            default:
                listFoods(req, resp);
        }
    }

    // ─────────────────────────────────────────────────────────────────────────
    // POST
    // ─────────────────────────────────────────────────────────────────────────
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        req.setCharacterEncoding("UTF-8");
        String action = req.getParameter("action");
        if (action == null) action = "";

        switch (action) {
            case "add":
                addFood(req, resp);
                break;
            case "update":
                updateFood(req, resp);
                break;
            default:
                resp.sendRedirect(req.getContextPath() + "/food?action=list");
        }
    }

    // ─────────────────────────────────────────────────────────────────────────
    // LIST all foods → menu.jsp
    // ─────────────────────────────────────────────────────────────────────────
    private void listFoods(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        List<Food> foods = foodDAO.getAllFoods();
        req.setAttribute("foods", foods);
        req.getRequestDispatcher("/menu.jsp").forward(req, resp);
    }

    // ─────────────────────────────────────────────────────────────────────────
    // ADD food (Admin only)
    // ─────────────────────────────────────────────────────────────────────────
    private void addFood(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        if (!isAdmin(req)) {
            resp.sendRedirect(req.getContextPath() + "/login.jsp");
            return;
        }

        Food food = buildFoodFromRequest(req);
        boolean success = foodDAO.addFood(food);

        if (success) {
            resp.sendRedirect(req.getContextPath() + "/admin/manage-food.jsp?msg=added");
        } else {
            resp.sendRedirect(req.getContextPath() + "/admin/manage-food.jsp?error=failed");
        }
    }

    // ─────────────────────────────────────────────────────────────────────────
    // SHOW EDIT FORM — pre-fill with existing food data
    // ─────────────────────────────────────────────────────────────────────────
    private void showEditForm(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        if (!isAdmin(req)) {
            resp.sendRedirect(req.getContextPath() + "/login.jsp");
            return;
        }

        int foodId = Integer.parseInt(req.getParameter("id"));
        Food food  = foodDAO.getFoodById(foodId);

        // Load all foods too so the manage page can still show the list
        List<Food> foods = foodDAO.getAllFoodsAdmin();

        req.setAttribute("editFood", food);
        req.setAttribute("foods",    foods);
        req.getRequestDispatcher("/admin/manage-food.jsp").forward(req, resp);
    }

    // ─────────────────────────────────────────────────────────────────────────
    // UPDATE food (Admin only)
    // ─────────────────────────────────────────────────────────────────────────
    private void updateFood(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        if (!isAdmin(req)) {
            resp.sendRedirect(req.getContextPath() + "/login.jsp");
            return;
        }

        Food food = buildFoodFromRequest(req);
        food.setId(Integer.parseInt(req.getParameter("foodId")));

        boolean success = foodDAO.updateFood(food);

        if (success) {
            resp.sendRedirect(req.getContextPath() + "/admin/manage-food.jsp?msg=updated");
        } else {
            resp.sendRedirect(req.getContextPath() + "/admin/manage-food.jsp?error=updateFailed");
        }
    }

    // ─────────────────────────────────────────────────────────────────────────
    // DELETE food (Admin only)
    // ─────────────────────────────────────────────────────────────────────────
    private void deleteFood(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        if (!isAdmin(req)) {
            resp.sendRedirect(req.getContextPath() + "/login.jsp");
            return;
        }

        int foodId = Integer.parseInt(req.getParameter("id"));
        foodDAO.deleteFood(foodId);
        resp.sendRedirect(req.getContextPath() + "/admin/manage-food.jsp?msg=deleted");
    }

    // ─────────────────────────────────────────────────────────────────────────
    // FILTER by category
    // ─────────────────────────────────────────────────────────────────────────
    private void filterByCategory(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String category  = req.getParameter("category");
        List<Food> foods = foodDAO.getFoodsByCategory(category);
        req.setAttribute("foods",    foods);
        req.setAttribute("category", category);
        req.getRequestDispatcher("/menu.jsp").forward(req, resp);
    }

    // ─────────────────────────────────────────────────────────────────────────
    // HELPERS
    // ─────────────────────────────────────────────────────────────────────────
    /** Build a Food bean from HTTP request parameters */
    private Food buildFoodFromRequest(HttpServletRequest req) {
        Food food = new Food();
        food.setName(req.getParameter("name"));
        food.setDescription(req.getParameter("description"));
        food.setPrice(Double.parseDouble(req.getParameter("price")));
        food.setCategory(req.getParameter("category"));
        food.setImageUrl(req.getParameter("imageUrl"));
        food.setAvailable("on".equals(req.getParameter("available")) || "true".equals(req.getParameter("available")));
        return food;
    }

    /** Returns true only if a logged-in ADMIN is making the request */
    private boolean isAdmin(HttpServletRequest req) {
        HttpSession session = req.getSession(false);
        if (session == null) return false;
        return "ADMIN".equals(session.getAttribute("userRole"));
    }
}

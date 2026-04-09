package controller;

import dao.FoodDAO;
import dao.OrderDAO;
import model.Food;
import model.Order;
import model.OrderItem;
import model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.util.*;

/**
 * OrderServlet.java — Controller for cart and order operations.
 *
 * URL pattern: /order
 *
 * Actions:
 *  → "addToCart"    : POST — add a food item to the session cart
 *  → "removeFromCart: GET  — remove a food from the cart
 *  → "viewCart"     : GET  — show cart.jsp
 *  → "updateCart"   : POST — change quantity in cart
 *  → "placeOrder"   : POST — convert cart to a DB order
 *  → "myOrders"     : GET  — list user's orders
 *  → "allOrders"    : GET  — admin: all orders
 *  → "updateStatus" : POST — admin: change order status
 *
 * Cart data structure stored in session:
 *   cart → HashMap<Integer foodId, int[] {quantity, unitPrice_as_int}>
 *   We store price as (int)(price * 100) to avoid floating-point issues in HashMap.
 *   When reading, divide by 100.0 to recover the double.
 */
@WebServlet("/order")
public class OrderServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private final OrderDAO orderDAO = new OrderDAO();
    private final FoodDAO  foodDAO  = new FoodDAO();

    // ─────────────────────────────────────────────────────────────────────────
    // GET
    // ─────────────────────────────────────────────────────────────────────────
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String action = req.getParameter("action");
        if (action == null) action = "viewCart";

        switch (action) {
            case "viewCart":
                showCart(req, resp);
                break;
            case "removeFromCart":
                removeFromCart(req, resp);
                break;
            case "myOrders":
                showMyOrders(req, resp);
                break;
            case "allOrders":
                showAllOrders(req, resp);
                break;
            default:
                showCart(req, resp);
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
            case "addToCart":
                addToCart(req, resp);
                break;
            case "updateCart":
                updateCart(req, resp);
                break;
            case "placeOrder":
                placeOrder(req, resp);
                break;
            case "updateStatus":
                updateOrderStatus(req, resp);
                break;
            default:
                resp.sendRedirect(req.getContextPath() + "/menu.jsp");
        }
    }

    // ─────────────────────────────────────────────────────────────────────────
    // ADD TO CART
    // ─────────────────────────────────────────────────────────────────────────
    @SuppressWarnings("unchecked")
    private void addToCart(HttpServletRequest req, HttpServletResponse resp)
            throws IOException {

        if (!isLoggedIn(req)) {
            resp.sendRedirect(req.getContextPath() + "/login.jsp");
            return;
        }

        int foodId = Integer.parseInt(req.getParameter("foodId"));
        int qty    = 1; // always add 1 at a time; user adjusts in cart

        Food food = foodDAO.getFoodById(foodId);
        if (food == null) {
            resp.sendRedirect(req.getContextPath() + "/food?action=list");
            return;
        }

        HttpSession session = req.getSession();
        Map<Integer, int[]> cart = (Map<Integer, int[]>) session.getAttribute("cart");
        if (cart == null) {
            cart = new LinkedHashMap<>();  // LinkedHashMap preserves insertion order
        }

        if (cart.containsKey(foodId)) {
            cart.get(foodId)[0] += qty;  // increment quantity
        } else {
            // Store price as paise (×100) to avoid floating-point map keys
            cart.put(foodId, new int[]{ qty, (int)(food.getPrice() * 100) });
        }

        session.setAttribute("cart", cart);
        resp.sendRedirect(req.getContextPath() + "/order?action=viewCart");
    }

    // ─────────────────────────────────────────────────────────────────────────
    // SHOW CART
    // ─────────────────────────────────────────────────────────────────────────
    @SuppressWarnings("unchecked")
    private void showCart(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);
        Map<Integer, int[]> cart = (session != null)
                ? (Map<Integer, int[]>) session.getAttribute("cart")
                : null;

        List<Map<String, Object>> cartItems = new ArrayList<>();
        double grandTotal = 0;

        if (cart != null && !cart.isEmpty()) {
            for (Map.Entry<Integer, int[]> entry : cart.entrySet()) {
                Food food = foodDAO.getFoodById(entry.getKey());
                if (food == null) continue;

                int    qty      = entry.getValue()[0];
                double price    = entry.getValue()[1] / 100.0;  // convert back
                double subtotal = qty * price;

                Map<String, Object> item = new HashMap<>();
                item.put("food",     food);
                item.put("quantity", qty);
                item.put("subtotal", subtotal);
                cartItems.add(item);

                grandTotal += subtotal;
            }
        }

        req.setAttribute("cartItems",  cartItems);
        req.setAttribute("grandTotal", grandTotal);
        req.getRequestDispatcher("/cart.jsp").forward(req, resp);
    }

    // ─────────────────────────────────────────────────────────────────────────
    // REMOVE FROM CART
    // ─────────────────────────────────────────────────────────────────────────
    @SuppressWarnings("unchecked")
    private void removeFromCart(HttpServletRequest req, HttpServletResponse resp)
            throws IOException {

        int foodId = Integer.parseInt(req.getParameter("foodId"));

        HttpSession session = req.getSession(false);
        if (session != null) {
            Map<Integer, int[]> cart = (Map<Integer, int[]>) session.getAttribute("cart");
            if (cart != null) {
                cart.remove(foodId);
            }
        }
        resp.sendRedirect(req.getContextPath() + "/order?action=viewCart");
    }

    // ─────────────────────────────────────────────────────────────────────────
    // UPDATE CART QUANTITIES
    // ─────────────────────────────────────────────────────────────────────────
    @SuppressWarnings("unchecked")
    private void updateCart(HttpServletRequest req, HttpServletResponse resp)
            throws IOException {

        HttpSession session = req.getSession(false);
        if (session == null) {
            resp.sendRedirect(req.getContextPath() + "/order?action=viewCart");
            return;
        }

        Map<Integer, int[]> cart = (Map<Integer, int[]>) session.getAttribute("cart");
        if (cart != null) {
            for (Map.Entry<Integer, int[]> entry : cart.entrySet()) {
                String param = req.getParameter("qty_" + entry.getKey());
                if (param != null) {
                    int newQty = Integer.parseInt(param);
                    if (newQty <= 0) {
                        cart.remove(entry.getKey());
                    } else {
                        entry.getValue()[0] = newQty;
                    }
                }
            }
        }

        resp.sendRedirect(req.getContextPath() + "/order?action=viewCart");
    }

    // ─────────────────────────────────────────────────────────────────────────
    // PLACE ORDER — convert cart to DB rows
    // ─────────────────────────────────────────────────────────────────────────
    @SuppressWarnings("unchecked")
    private void placeOrder(HttpServletRequest req, HttpServletResponse resp)
            throws IOException {

        if (!isLoggedIn(req)) {
            resp.sendRedirect(req.getContextPath() + "/login.jsp");
            return;
        }

        HttpSession session = req.getSession();
        User user = (User) session.getAttribute("loggedUser");
        Map<Integer, int[]> cart = (Map<Integer, int[]>) session.getAttribute("cart");

        if (cart == null || cart.isEmpty()) {
            resp.sendRedirect(req.getContextPath() + "/order?action=viewCart&error=emptyCart");
            return;
        }

        // Build Order header
        Order order = new Order();
        order.setUserId(user.getId());
        order.setDeliveryAddress(req.getParameter("deliveryAddress"));

        // Calculate total from cart
        double total = 0;
        for (int[] val : cart.values()) {
            total += (val[0] * val[1]) / 100.0;
        }
        order.setTotalAmount(total);

        // Convert price int[] back to double[] map for DAO
        Map<Integer, int[]> cartForDAO = new LinkedHashMap<>(cart);

        int newOrderId = orderDAO.placeOrder(order, cartForDAO);

        if (newOrderId != -1) {
            session.removeAttribute("cart"); // clear cart after successful order
            resp.sendRedirect(req.getContextPath() + "/order?action=myOrders&msg=placed&orderId=" + newOrderId);
        } else {
            resp.sendRedirect(req.getContextPath() + "/order?action=viewCart&error=orderFailed");
        }
    }

    // ─────────────────────────────────────────────────────────────────────────
    // MY ORDERS
    // ─────────────────────────────────────────────────────────────────────────
    private void showMyOrders(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        if (!isLoggedIn(req)) {
            resp.sendRedirect(req.getContextPath() + "/login.jsp");
            return;
        }

        User user = (User) req.getSession().getAttribute("loggedUser");
        List<Order> orders = orderDAO.getOrdersByUserId(user.getId());
        req.setAttribute("orders", orders);
        req.getRequestDispatcher("/orders.jsp").forward(req, resp);
    }

    // ─────────────────────────────────────────────────────────────────────────
    // ALL ORDERS (Admin)
    // ─────────────────────────────────────────────────────────────────────────
    private void showAllOrders(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        if (!isAdmin(req)) {
            resp.sendRedirect(req.getContextPath() + "/login.jsp");
            return;
        }

        List<Order> orders = orderDAO.getAllOrders();
        req.setAttribute("orders", orders);
        req.getRequestDispatcher("/admin/manage-orders.jsp").forward(req, resp);
    }

    // ─────────────────────────────────────────────────────────────────────────
    // UPDATE ORDER STATUS (Admin)
    // ─────────────────────────────────────────────────────────────────────────
    private void updateOrderStatus(HttpServletRequest req, HttpServletResponse resp)
            throws IOException {

        if (!isAdmin(req)) {
            resp.sendRedirect(req.getContextPath() + "/login.jsp");
            return;
        }

        int    orderId = Integer.parseInt(req.getParameter("orderId"));
        String status  = req.getParameter("status");
        orderDAO.updateOrderStatus(orderId, status);
        resp.sendRedirect(req.getContextPath() + "/order?action=allOrders&msg=statusUpdated");
    }

    // ─────────────────────────────────────────────────────────────────────────
    // HELPERS
    // ─────────────────────────────────────────────────────────────────────────
    private boolean isLoggedIn(HttpServletRequest req) {
        HttpSession s = req.getSession(false);
        return s != null && s.getAttribute("loggedUser") != null;
    }

    private boolean isAdmin(HttpServletRequest req) {
        HttpSession s = req.getSession(false);
        return s != null && "ADMIN".equals(s.getAttribute("userRole"));
    }
}

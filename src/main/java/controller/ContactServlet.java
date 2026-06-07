package controller;

import dao.ContactDAO;
import model.Contact;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.util.List;

/**
 * ============================================================
 *  ContactServlet.java — The Controller
 * ============================================================
 *
 *  PURPOSE:
 *  The Servlet is the heart of a Java web application.
 *  It sits between the user's browser and your business logic:
 *
 *  Browser → HTTP Request → Servlet → DAO → MySQL
 *  Browser ← HTTP Response ← Servlet ← DAO ← MySQL
 *
 *  HOW SERVLETS WORK (for beginners):
 *
 *  ① A user types a URL or submits a form → browser sends an HTTP request.
 *  ② Tomcat receives the request and checks web.xml (or @WebServlet annotation)
 *     to find which Servlet handles this URL.
 *  ③ Tomcat calls doGet() for GET requests, doPost() for POST requests.
 *  ④ The Servlet reads request parameters, calls the DAO, and:
 *     a) Sends JSON back (REST style) — we do this for form submission
 *     b) Forwards to a JSP page to render HTML — we do this for admin view
 *
 *  URL PATTERNS HANDLED:
 *  POST /ContactServlet           → submitInquiry (saves form data, returns JSON)
 *  GET  /ContactServlet?action=admin     → view all inquiries (admin.jsp)
 *  GET  /ContactServlet?action=delete&id=5 → delete inquiry id=5, redirect to admin
 *
 *  @WebServlet annotation:
 *  Maps this Servlet to the URL pattern "/ContactServlet".
 *  This is equivalent to adding a <servlet-mapping> in web.xml.
 *  Tomcat reads this annotation at startup.
 * ============================================================
 */
@WebServlet("/ContactServlet")
public class ContactServlet extends HttpServlet {

    // Create ONE instance of the DAO — it's stateless so it's safe to share
    private final ContactDAO contactDAO = new ContactDAO();

    // ── POST Handler — Form Submission ─────────────────────────────────────────

    /**
     * Called when the browser sends a POST request (form submit).
     *
     * We return a JSON response instead of forwarding to a JSP.
     * This keeps the frontend flexible — the same endpoint works for
     * both traditional forms and modern fetch() API calls.
     *
     * @param request   Contains all HTTP request data (headers, body, parameters)
     * @param response  We write the HTTP response (status code + body) here
     */
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
    	System.out.println("🔥 doPost HIT");
        // Tell the browser we're sending back JSON
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");

        // ── Step 1: Read form parameters ──────────────────────────────────────
        // request.getParameter("name") reads <input name="name"> from the form.
        // .trim() removes leading/trailing whitespace.
        String name    = getParam(request, "name");
        String email   = getParam(request, "email");
        String phone   = getParam(request, "phone");
        String service = getParam(request, "service");
        String message = getParam(request, "message");

        // ── Step 2: Server-side validation ────────────────────────────────────
        // We ALWAYS validate on the server even if the frontend also validates.
        // A malicious user can bypass frontend validation (e.g., using curl or Postman).
        String validationError = validateInput(name, email, phone, service, message);
        if (validationError != null) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST); // 400
            response.getWriter().write("{\"status\":\"error\",\"message\":\"" + validationError + "\"}");
            return; // Stop processing
        }

        // ── Step 3: Build the Contact model object ─────────────────────────────
        Contact contact = new Contact(name, email, phone, service, message);

        // ── Step 4: Call DAO to persist to MySQL ───────────────────────────────
        boolean success = contactDAO.insertContact(contact);

        // ── Step 5: Send JSON response ─────────────────────────────────────────
        if (success) {
            response.setStatus(HttpServletResponse.SC_OK); // 200
            response.getWriter().write(
                "{\"status\":\"ok\"," +
                "\"message\":\"Thank you! Your inquiry has been received. We'll be in touch within one business day.\"," +
                "\"id\":" + contact.getId() + "}"
            );
        } else {
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR); // 500
            response.getWriter().write("{\"status\":\"error\",\"message\":\"Database error. Please try again later.\"}");
        }
    }

    // ── GET Handler — Admin View + Delete ──────────────────────────────────────

    /**
     * Called when the browser sends a GET request.
     * We use the "action" query parameter to decide what to do:
     *   ?action=admin  → show all inquiries
     *   ?action=delete → delete one inquiry, then redirect
     *   (no action)    → redirect to admin view
     */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String action = request.getParameter("action");

        if ("delete".equalsIgnoreCase(action)) {
            handleDelete(request, response);
        } else {
            // Default: show the admin panel
            handleAdminView(request, response);
        }
    }

    // ── Private Helper: Show Admin Panel ─────────────────────────────────────

    /**
     * Fetches all contacts from the database and forwards to admin.jsp.
     *
     * request.setAttribute("contacts", list) stores the list in the
     * request scope — like putting it in a bag to carry to the JSP.
     * The JSP reads it using ${contacts} (JSTL EL expression).
     *
     * RequestDispatcher.forward() hands control from the Servlet to the JSP.
     * The URL in the browser doesn't change (unlike a redirect).
     */
    private void handleAdminView(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // Fetch all contacts from MySQL via DAO
        List<Contact> contacts = contactDAO.getAllContacts();

        // Store the list in the request so admin.jsp can access it
        request.setAttribute("contacts", contacts);
        request.setAttribute("totalCount", contacts.size());

        // Forward to admin.jsp for rendering
        // Path is relative to the webapp root
        request.getRequestDispatcher("/admin.jsp").forward(request, response);
    }

    // ── Private Helper: Delete a Contact ─────────────────────────────────────

    /**
     * Reads the "id" parameter, calls the DAO to delete it,
     * then redirects back to the admin page.
     *
     * We use a POST-REDIRECT-GET pattern:
     * After a DELETE action, we redirect so refreshing the page
     * doesn't accidentally delete again.
     */
    private void handleDelete(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String idParam = request.getParameter("id");

        if (idParam == null || idParam.trim().isEmpty()) {
            // No id provided — redirect to admin with an error message
            response.sendRedirect(request.getContextPath() + "/ContactServlet?action=admin&error=missing_id");
            return;
        }

        try {
            int id = Integer.parseInt(idParam.trim());

            boolean deleted = contactDAO.deleteContact(id);

            if (deleted) {
                // Redirect to admin page with a success flash message
                response.sendRedirect(request.getContextPath() + "/ContactServlet?action=admin&success=deleted");
            } else {
                response.sendRedirect(request.getContextPath() + "/ContactServlet?action=admin&error=not_found");
            }

        } catch (NumberFormatException e) {
            // "id" parameter was not a valid integer
            System.err.println("[ContactServlet] Invalid id parameter: " + idParam);
            response.sendRedirect(request.getContextPath() + "/ContactServlet?action=admin&error=invalid_id");
        }
    }

    // ── Private Helper: Read and Sanitize Request Parameters ─────────────────

    /**
     * Safely reads a form parameter.
     * Returns an empty string (not null) if the parameter is missing.
     * .trim() removes whitespace from both ends.
     *
     * @param request  The HTTP request object
     * @param param    The parameter name (matches the form field's name attribute)
     * @return  The trimmed value, or "" if not present
     */
    private String getParam(HttpServletRequest request, String param) {
        String value = request.getParameter(param);
        return (value != null) ? value.trim() : "";
    }

    // ── Private Helper: Server-Side Input Validation ──────────────────────────

    /**
     * Validates all required form fields.
     *
     * WHY validate on the server?
     * - Frontend JS validation can be disabled or bypassed.
     * - Direct API calls (curl, Postman) skip the frontend entirely.
     * - Server validation is the last line of defense before the database.
     *
     * @return  null if all fields are valid; an error message string if not
     */
    private String validateInput(String name, String email, String phone,
                                  String service, String message) {

        // ── Name ──────────────────────────────────────────────────────────────
        if (name.isEmpty()) {
            return "Full name is required.";
        }
        if (name.length() < 2 || name.length() > 100) {
            return "Name must be between 2 and 100 characters.";
        }

        // ── Email ─────────────────────────────────────────────────────────────
        if (email.isEmpty()) {
            return "Email address is required.";
        }
        // Simple regex: must have something@something.something
        if (!email.matches("^[^\\s@]+@[^\\s@]+\\.[^\\s@]+$")) {
            return "Please enter a valid email address.";
        }
        if (email.length() > 150) {
            return "Email address is too long.";
        }

        // ── Phone ─────────────────────────────────────────────────────────────
        if (phone.isEmpty()) {
            return "Phone number is required.";
        }
        // Allow digits, spaces, +, -, (, ) — common phone number formats
        if (!phone.matches("^[\\+]?[\\d\\s\\-\\(\\)]{8,20}$")) {
            return "Please enter a valid phone number (8-20 digits).";
        }

        // ── Service ───────────────────────────────────────────────────────────
        if (service.isEmpty()) {
            return "Please select a service.";
        }
        // Only allow values that exist in the frontend dropdown (whitelist validation)
        if (!service.matches("web-design|web-development|ui-ux|digital-marketing|branding|other")) {
            return "Invalid service selection.";
        }

        // ── Message ───────────────────────────────────────────────────────────
        if (message.isEmpty()) {
            return "Project description is required.";
        }
        if (message.length() < 20) {
            return "Project description must be at least 20 characters.";
        }
        if (message.length() > 5000) {
            return "Project description must not exceed 5000 characters.";
        }

        return null; // All validations passed
    }
}

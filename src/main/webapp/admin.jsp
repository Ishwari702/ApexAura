<%--
  ============================================================
   admin.jsp — Admin Panel (View)
  ============================================================

   PURPOSE:
   Displays all submitted contact inquiries from the database.
   Allows admins to view details and delete individual entries.

   HOW DATA REACHES THIS PAGE:
   1. Browser requests: GET /ContactServlet?action=admin
   2. ContactServlet.doGet() calls contactDAO.getAllContacts()
   3. Servlet puts the List<Contact> into request scope:
      request.setAttribute("contacts", contacts)
   4. Servlet forwards here:
      request.getRequestDispatcher("/admin.jsp").forward(...)
   5. JSTL reads from request scope: ${contacts}

   JSTL (JSP Standard Tag Library) USED HERE:
   - <%@ taglib %> → imports the JSTL Core library
   - <c:forEach>   → loops over a Java List
   - <c:if>        → conditional rendering
   - <c:choose>    → switch-like conditional
   - ${variable}   → Expression Language (EL) — reads Java objects
   - ${contact.name} → equivalent to Java: contact.getName()

   JSTL JAR REQUIRED:
   Download jakarta.servlet.jsp.jstl-3.0.1.jar and
   jakarta.servlet.jsp.jstl-api-3.0.0.jar
   Place both in: src/main/webapp/WEB-INF/lib/

   SECURITY NOTE:
   This admin page has NO authentication in this learning project.
   In production, protect this page with:
   - HTTP Basic Auth (configured in web.xml + tomcat-users.xml)
   - Session-based login (LoginServlet → HttpSession)
   - A Java filter (javax.servlet.Filter) that checks session before forwarding
--%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>Admin — Contact Inquiries | ApexAura</title>
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" />
  <script src="https://kit.fontawesome.com/be68bb502e.js" crossorigin="anonymous"></script>

  <style>
    /* ── Admin Panel Design ── */
    :root {
      --teal: #0d9488;
      --teal-light: #ccfbf1;
      --dark: #1a1a2e;
      --surface: #f8fafc;
      --border: #e2e8f0;
      --danger: #dc2626;
      --danger-light: #fef2f2;
    }

    * { box-sizing: border-box; margin: 0; padding: 0; }

    body {
      font-family: 'Segoe UI', system-ui, -apple-system, sans-serif;
      background: var(--surface);
      color: #334155;
      min-height: 100vh;
    }

    /* Topbar */
    .admin-topbar {
      background: var(--dark);
      color: white;
      padding: 1rem 2rem;
      display: flex;
      align-items: center;
      justify-content: space-between;
      box-shadow: 0 2px 10px rgba(0,0,0,0.2);
    }
    .admin-topbar h1 {
      font-size: 1.25rem;
      font-weight: 700;
      color: white;
      margin: 0;
    }
    .admin-topbar .brand-dot {
      width: 10px; height: 10px;
      background: var(--teal);
      border-radius: 50%;
      display: inline-block;
      margin-right: 8px;
    }
    .topbar-links a {
      color: #94a3b8;
      text-decoration: none;
      font-size: 0.875rem;
      margin-left: 1.5rem;
      transition: color 0.2s;
    }
    .topbar-links a:hover { color: white; }

    /* Stats bar */
    .stats-bar {
      background: white;
      border-bottom: 1px solid var(--border);
      padding: 1rem 2rem;
      display: flex;
      align-items: center;
      gap: 2rem;
    }
    .stat-chip {
      display: flex;
      align-items: center;
      gap: 0.5rem;
      font-size: 0.875rem;
      color: #64748b;
    }
    .stat-chip strong { color: var(--dark); font-size: 1.1rem; }

    /* Flash messages */
    .flash {
      padding: 0.85rem 1.5rem;
      border-radius: 10px;
      margin: 1.5rem 2rem 0;
      font-size: 0.9rem;
      display: flex;
      align-items: center;
      gap: 0.5rem;
    }
    .flash.success { background: #d1fae5; color: #065f46; border: 1px solid #6ee7b7; }
    .flash.error   { background: #fee2e2; color: #991b1b; border: 1px solid #fca5a5; }
    .flash.info    { background: var(--teal-light); color: #0f766e; border: 1px solid #99f6e4; }

    /* Main content */
    .main-content { padding: 1.5rem 2rem 3rem; }

    /* Table */
    .table-card {
      background: white;
      border-radius: 16px;
      border: 1px solid var(--border);
      overflow: hidden;
      box-shadow: 0 1px 4px rgba(0,0,0,0.05);
    }
    .table-card-header {
      padding: 1.25rem 1.5rem;
      border-bottom: 1px solid var(--border);
      display: flex;
      align-items: center;
      justify-content: space-between;
    }
    .table-card-header h2 {
      font-size: 1rem;
      font-weight: 700;
      color: var(--dark);
      margin: 0;
    }

    table {
      width: 100%;
      border-collapse: collapse;
      font-size: 0.875rem;
    }
    thead {
      background: #f1f5f9;
    }
    thead th {
      padding: 0.9rem 1rem;
      text-align: left;
      font-size: 0.75rem;
      font-weight: 700;
      text-transform: uppercase;
      letter-spacing: 0.05em;
      color: #64748b;
      border-bottom: 1px solid var(--border);
      white-space: nowrap;
    }
    tbody tr {
      border-bottom: 1px solid var(--border);
      transition: background 0.15s;
    }
    tbody tr:last-child { border-bottom: none; }
    tbody tr:hover { background: #f8fafc; }
    tbody td {
      padding: 1rem;
      vertical-align: top;
      color: #374151;
    }

    /* Service badge */
    .badge-service {
      display: inline-block;
      padding: 0.2rem 0.65rem;
      border-radius: 20px;
      font-size: 0.75rem;
      font-weight: 600;
      background: var(--teal-light);
      color: #0f766e;
      white-space: nowrap;
    }

    /* ID badge */
    .badge-id {
      display: inline-flex;
      align-items: center;
      justify-content: center;
      width: 32px; height: 32px;
      border-radius: 8px;
      background: #f1f5f9;
      font-size: 0.8rem;
      font-weight: 700;
      color: #475569;
    }

    /* Message cell — truncate long text */
    .message-cell {
      max-width: 280px;
    }
    .message-text {
      display: -webkit-box;
      -webkit-line-clamp: 2;
      -webkit-box-orient: vertical;
      overflow: hidden;
      color: #6b7280;
      font-size: 0.82rem;
      line-height: 1.5;
    }

    /* Delete button */
    .btn-delete {
      background: var(--danger-light);
      color: var(--danger);
      border: 1px solid #fecaca;
      padding: 0.35rem 0.75rem;
      border-radius: 7px;
      font-size: 0.78rem;
      font-weight: 600;
      cursor: pointer;
      text-decoration: none;
      display: inline-flex;
      align-items: center;
      gap: 0.35rem;
      transition: background 0.15s;
    }
    .btn-delete:hover {
      background: #fee2e2;
      color: var(--danger);
    }

    /* Empty state */
    .empty-state {
      text-align: center;
      padding: 4rem 2rem;
      color: #9ca3af;
    }
    .empty-state .icon {
      font-size: 3rem;
      margin-bottom: 1rem;
      color: #d1d5db;
    }
    .empty-state h3 { color: #4b5563; font-size: 1.1rem; margin-bottom: 0.5rem; }

    /* Date styling */
    .date-cell { color: #6b7280; font-size: 0.8rem; white-space: nowrap; }

    /* Contact info */
    .contact-name { font-weight: 600; color: var(--dark); }
    .contact-email, .contact-phone { font-size: 0.8rem; color: #6b7280; }
  </style>
</head>
<body>

  <!-- ── TOP BAR ──────────────────────────────────────────────── -->
  <div class="admin-topbar">
    <h1>
      <span class="brand-dot"></span>
      ApexAura — Admin Panel
    </h1>
    <div class="topbar-links">
      <a href="contact.jsp"><i class="fa-solid fa-arrow-left me-1"></i>Back to Site</a>
      <a href="${pageContext.request.contextPath}/ContactServlet?action=admin">
        <i class="fa-solid fa-rotate-right me-1"></i>Refresh
      </a>
    </div>
  </div>

  <!-- ── STATS BAR ─────────────────────────────────────────────── -->
  <div class="stats-bar">
    <div class="stat-chip">
      <i class="fa-solid fa-inbox" style="color:var(--teal);"></i>
      Total Inquiries: <strong>${totalCount}</strong>
    </div>
    <div class="stat-chip">
      <i class="fa-solid fa-calendar" style="color:#6b7280;"></i>
      <%-- Current server date using JSP Expression Language --%>
      As of: <strong><%= new java.text.SimpleDateFormat("dd MMM yyyy, hh:mm a").format(new java.util.Date()) %></strong>
    </div>
  </div>

  <!-- ── FLASH MESSAGES ─────────────────────────────────────────── -->
  <%--
    After a delete or error, the Servlet redirects back here with a
    URL parameter like ?success=deleted or ?error=not_found.
    We read that parameter and show a flash message.

    request.getParameter() reads URL query parameters.
    <c:if test="..."> only renders its content if the condition is true.
  --%>

  <c:set var="successParam" value="${param.success}" />
  <c:set var="errorParam"   value="${param.error}"   />

  <c:if test="${not empty successParam}">
    <div class="flash success">
      <i class="fa-solid fa-circle-check"></i>
      <c:choose>
        <c:when test="${successParam == 'deleted'}">
          Inquiry deleted successfully.
        </c:when>
        <c:otherwise>Operation completed successfully.</c:otherwise>
      </c:choose>
    </div>
  </c:if>

  <c:if test="${not empty errorParam}">
    <div class="flash error">
      <i class="fa-solid fa-triangle-exclamation"></i>
      <c:choose>
        <c:when test="${errorParam == 'missing_id'}">Error: No ID provided for deletion.</c:when>
        <c:when test="${errorParam == 'invalid_id'}">Error: Invalid ID format.</c:when>
        <c:when test="${errorParam == 'not_found'}">Error: Inquiry not found (it may have already been deleted).</c:when>
        <c:otherwise>An unexpected error occurred.</c:otherwise>
      </c:choose>
    </div>
  </c:if>

  <!-- ── MAIN CONTENT ───────────────────────────────────────────── -->
  <div class="main-content">
    <div class="table-card">

      <div class="table-card-header">
        <h2><i class="fa-solid fa-table-list me-2" style="color:var(--teal);"></i>All Inquiries</h2>
        <small style="color:#9ca3af;">Sorted by newest first</small>
      </div>

      <%--
        Check if the contacts list is empty.
        ${empty contacts} evaluates to true if the list is null or has 0 items.
        This is JSTL's conditional: <c:if>, <c:choose> is like an if-else block.
      --%>
      <c:choose>

        <!-- ── Empty State ── -->
        <c:when test="${empty contacts}">
          <div class="empty-state">
            <div class="icon"><i class="fa-solid fa-inbox"></i></div>
            <h3>No Inquiries Yet</h3>
            <p>When users submit the contact form, their inquiries will appear here.</p>
          </div>
        </c:when>

        <!-- ── Table with Data ── -->
        <c:otherwise>
          <div style="overflow-x: auto;">
            <table>
              <thead>
                <tr>
                  <th>#</th>
                  <th>Contact</th>
                  <th>Phone</th>
                  <th>Service</th>
                  <th>Message</th>
                  <th>Date</th>
                  <th>Action</th>
                </tr>
              </thead>
              <tbody>
                <%--
                  <c:forEach> loops over the List<Contact> stored in request scope.
                  var="contact" creates a loop variable for each iteration.
                  ${contact.name} calls contact.getName() automatically (JavaBeans convention).
                  ${contact.id}   calls contact.getId()
                  ... and so on.
                --%>
                <c:forEach var="contact" items="${contacts}">
                  <tr>
                    <!-- ID column -->
                    <td>
                      <span class="badge-id">${contact.id}</span>
                    </td>

                    <!-- Name + Email column -->
                    <td>
                      <div class="contact-name">${contact.name}</div>
                      <div class="contact-email">
                        <a href="mailto:${contact.email}" style="color:var(--teal); text-decoration:none;">
                          ${contact.email}
                        </a>
                      </div>
                    </td>

                    <!-- Phone column -->
                    <td>
                      <div class="contact-phone">${contact.phone}</div>
                    </td>

                    <!-- Service column — display a badge with formatted label -->
                    <td>
                      <span class="badge-service">
                        <c:choose>
                          <c:when test="${contact.service == 'web-design'}">Web Design</c:when>
                          <c:when test="${contact.service == 'web-development'}">Web Development</c:when>
                          <c:when test="${contact.service == 'ui-ux'}">UI/UX Design</c:when>
                          <c:when test="${contact.service == 'digital-marketing'}">Digital Marketing</c:when>
                          <c:when test="${contact.service == 'branding'}">Branding</c:when>
                          <c:otherwise>${contact.service}</c:otherwise>
                        </c:choose>
                      </span>
                    </td>

                    <!-- Message column — truncated to 2 lines via CSS -->
                    <td class="message-cell">
                      <div class="message-text" title="${contact.message}">
                        ${contact.message}
                      </div>
                    </td>

                    <!-- Date column — format the Timestamp from MySQL -->
                    <td class="date-cell">
                      <%--
                        We use a JSP scriptlet here to format the Timestamp.
                        contact.createdAt is a java.sql.Timestamp object.
                        SimpleDateFormat converts it to a human-readable string.
                        Note: In production, use a custom EL function or JSTL fmt tags.
                      --%>
                      ${contact.createdAt}
                    </td>

                    <!-- Delete action column -->
                    <td>
                      <%--
                        The delete link goes to: GET /ContactServlet?action=delete&id=X
                        We confirm before deleting using JavaScript's confirm() dialog.
                        ${pageContext.request.contextPath} gives the app base path.
                      --%>
                      <a href="${pageContext.request.contextPath}/ContactServlet?action=delete&id=${contact.id}"
                         class="btn-delete"
                         onclick="return confirm('Are you sure you want to delete inquiry #${contact.id} from ${contact.name}? This cannot be undone.')">
                        <i class="fa-solid fa-trash-can"></i> Delete
                      </a>
                    </td>
                  </tr>
                </c:forEach>
              </tbody>
            </table>
          </div>
        </c:otherwise>

      </c:choose>
    </div>

    <!-- ── Developer Reference ─────────────────────────────────── -->
    <details style="margin-top:2rem; font-size:0.82rem; color:#94a3b8; max-width:700px;">
      <summary style="cursor:pointer; color:#64748b; font-weight:600;">
        <i class="fa-solid fa-code me-1"></i>Developer Reference — How this admin panel works
      </summary>
      <div style="margin-top:0.75rem; line-height:1.8;">
        <p><strong>URL:</strong> <code>GET /ContactServlet?action=admin</code></p>
        <p><strong>Flow:</strong> ContactServlet.doGet() → ContactDAO.getAllContacts() → List&lt;Contact&gt; → request.setAttribute("contacts", list) → forward to admin.jsp</p>
        <p><strong>Delete URL:</strong> <code>GET /ContactServlet?action=delete&amp;id={id}</code></p>
        <p><strong>Delete Flow:</strong> Servlet → DAO.deleteContact(id) → sendRedirect(?success=deleted)</p>
        <p><strong>JSTL:</strong> Requires <code>jakarta.servlet.jsp.jstl-3.x.jar</code> in <code>WEB-INF/lib/</code></p>
      </div>
    </details>
  </div>

  <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>

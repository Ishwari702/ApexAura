<%--
  ============================================================
   contact.jsp — The Contact Form Page (View)
  ============================================================

   PURPOSE:
   This JSP (JavaServer Page) is the user-facing contact form.
   It's essentially HTML with the ability to embed Java/JSTL.

   HOW JSP DIFFERS FROM HTML:
   ① JSP files are processed on the SERVER before being sent to the browser.
      The browser always receives plain HTML — it never sees JSP tags.
   ② You can embed Java expressions: <%= expression %>
   ③ You can write Java code in scriptlets: <% code %>
   ④ JSTL (JSP Standard Tag Library) gives cleaner tags: <c:if>, <c:forEach>

   WHAT THIS PAGE DOES:
   - Displays the contact form
   - The form submits via JavaScript fetch() to /ContactServlet (POST)
   - JavaScript receives the JSON response and shows success/error message
   - The backend API endpoint /api/contact also works (same Servlet, different URL)

   NOTES FOR BEGINNERS:
   - This page is stored in: src/main/webapp/contact.jsp
   - Accessible at: http://localhost:8080/ApexAura/contact.jsp
   - The actual form processing happens in ContactServlet.java (doPost method)
--%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>Contact Us — ApexAura Digital Agency</title>

  <!-- Bootstrap CSS -->
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" />
  <!-- Font Awesome Icons -->
  <script src="https://kit.fontawesome.com/be68bb502e.js" crossorigin="anonymous"></script>
  <!-- Link to the original ApexAura stylesheet (copy css/style.css into webapp/css/) -->
  <link rel="stylesheet" href="css/style.css" />

  <style>
    /* ── Additional styles for the JSP form page ── */
    .form-feedback {
      display: none;
      padding: 1rem 1.25rem;
      border-radius: 10px;
      margin-top: 1rem;
      font-size: 0.95rem;
    }
    .form-feedback.success {
      background: #d1fae5;
      color: #065f46;
      border: 1px solid #6ee7b7;
    }
    .form-feedback.error {
      background: #fee2e2;
      color: #991b1b;
      border: 1px solid #fca5a5;
    }
    .btn-submit {
      background: var(--brand-teal, #0d9488);
      color: white;
      border: none;
      padding: 0.85rem 2rem;
      border-radius: 10px;
      font-size: 1rem;
      font-weight: 600;
      cursor: pointer;
      transition: opacity 0.2s;
    }
    .btn-submit:hover { opacity: 0.85; }
    .btn-submit:disabled { opacity: 0.5; cursor: not-allowed; }
    .spinner {
      display: inline-block;
      width: 16px; height: 16px;
      border: 2px solid white;
      border-top-color: transparent;
      border-radius: 50%;
      animation: spin 0.7s linear infinite;
      vertical-align: middle;
      margin-right: 6px;
    }
    @keyframes spin { to { transform: rotate(360deg); } }
  </style>
</head>
<body>

  <!-- ── NAVBAR ─────────────────────────────────────────────── -->
  <nav class="navbar navbar-expand-lg" aria-label="Main navigation">
    <div class="container">
      <a class="navbar-brand" href="index.html">
        <img src="images/lg.png" alt="ApexAura logo" />
      </a>
      <button class="navbar-toggler" type="button" data-bs-toggle="collapse"
        data-bs-target="#navbarNav" aria-controls="navbarNav"
        aria-expanded="false" aria-label="Toggle navigation">
        <span class="navbar-toggler-icon"></span>
      </button>
      <div class="collapse navbar-collapse" id="navbarNav">
        <ul class="navbar-nav ms-auto align-items-lg-center gap-1">
          <li class="nav-item"><a class="nav-link" href="index.html">Home</a></li>
          <li class="nav-item"><a class="nav-link" href="about.html">About</a></li>
          <li class="nav-item"><a class="nav-link" href="services.html">Services</a></li>
          <li class="nav-item"><a class="nav-link active" href="contact.jsp">Contact</a></li>
          <%-- Admin link (remove in production or add authentication) --%>
          <li class="nav-item ms-lg-2">
            <a href="<%= request.getContextPath() %>/ContactServlet?action=admin"
               style="font-size:0.85rem; color:#6b7280; text-decoration:none;">
              <i class="fa-solid fa-lock me-1"></i>Admin
            </a>
          </li>
        </ul>
      </div>
    </div>
  </nav>

  <!-- ── HERO ───────────────────────────────────────────────── -->
  <section class="page-hero" aria-label="Contact hero">
    <div class="container">
      <span class="section-label">Let's Talk</span>
      <h1 class="mt-2">Start a Conversation</h1>
      <p>Tell us about your project. We'll review it and get back to you within one business day — no sales pressure, just an honest conversation.</p>
    </div>
  </section>

  <!-- ── CONTACT FORM ───────────────────────────────────────── -->
  <section class="contact-page" aria-label="Contact form">
    <div class="container">
      <div class="row g-5">

        <!-- Info Cards (Left) -->
        <div class="col-lg-4">
          <div class="contact-info-card">
            <div class="contact-info-icon"><i class="fa-solid fa-location-dot"></i></div>
            <div class="contact-info-text">
              <h6>Office Address</h6>
              <p>3rd Floor, Tech Park, Wardha Road,<br />Nagpur, Maharashtra 440015, India</p>
            </div>
          </div>
          <div class="contact-info-card">
            <div class="contact-info-icon"><i class="fa-solid fa-envelope"></i></div>
            <div class="contact-info-text">
              <h6>Email Us</h6>
              <p><a href="mailto:hello@apexaura.in" style="color:var(--brand-teal);">hello@apexaura.in</a></p>
            </div>
          </div>
          <div class="contact-info-card">
            <div class="contact-info-icon"><i class="fa-solid fa-phone"></i></div>
            <div class="contact-info-text">
              <h6>Call Us</h6>
              <p>+91 98765 43210<br />Mon–Fri, 9:00 AM – 6:30 PM IST</p>
            </div>
          </div>
        </div>

        <!-- Contact Form (Right) -->
        <div class="col-lg-8">
          <div class="contact-full-form">
            <h3>Send Us a Message</h3>
            <p>Fill in the details below and we'll put together a tailored response for your project.</p>

            <%--
              HOW THIS FORM WORKS:
              - id="contactForm" → JavaScript targets this to intercept submit
              - There is NO action="" attribute on the form tag
              - JavaScript's fetch() sends data to /ContactServlet as POST
              - The Servlet processes and returns JSON
              - JS then shows the success or error message

              WHY NOT use action="/ContactServlet" directly on the <form>?
              Using fetch() (AJAX) means the page doesn't reload on submit.
              This gives a better user experience.
              If you wanted a full page reload approach, you'd add:
              action="<%= request.getContextPath() %>/ContactServlet" method="POST"
            --%>
            <form id="contactForm" novalidate>
              <div class="row g-3">
                <div class="col-md-6">
                  <div class="form-group">
                    <label for="name">Full Name *</label>
                    <input type="text" id="name" name="name" class="form-control"
                      placeholder="Your full name" required />
                    <div class="form-error" id="nameError"></div>
                  </div>
                </div>
                <div class="col-md-6">
                  <div class="form-group">
                    <label for="email">Email Address *</label>
                    <input type="email" id="email" name="email" class="form-control"
                      placeholder="you@company.com" required />
                    <div class="form-error" id="emailError"></div>
                  </div>
                </div>
                <div class="col-md-6">
                  <div class="form-group">
                    <label for="phone">Phone Number *</label>
                    <input type="tel" id="phone" name="phone" class="form-control"
                      placeholder="+91 XXXXX XXXXX" required />
                    <div class="form-error" id="phoneError"></div>
                  </div>
                </div>
                <div class="col-md-6">
                  <div class="form-group">
                    <label for="service">Service Required *</label>
                    <select id="service" name="service" class="form-select" required>
                      <option value="">Select a service</option>
                      <option value="web-design">Web Design</option>
                      <option value="web-development">Web Development</option>
                      <option value="ui-ux">UI/UX Design</option>
                      <option value="digital-marketing">Digital Marketing</option>
                      <option value="branding">Branding</option>
                      <option value="other">Other / Not Sure</option>
                    </select>
                    <div class="form-error" id="serviceError"></div>
                  </div>
                </div>
                <div class="col-12">
                  <div class="form-group">
                    <label for="message">Project Description *</label>
                    <textarea id="message" name="message" class="form-control" rows="5"
                      placeholder="Tell us about your project — what are you trying to achieve, what's your timeline, and any specific requirements?"
                      required></textarea>
                    <div class="form-error" id="messageError"></div>
                  </div>
                </div>
              </div>

              <!-- Success / Error Feedback -->
              <div id="formSuccess" class="form-feedback success">
                <i class="fa-solid fa-circle-check me-2"></i>
                <span id="successMessage">Thank you! Your inquiry has been received. We'll be in touch within one business day.</span>
              </div>
              <div id="formError" class="form-feedback error">
                <i class="fa-solid fa-triangle-exclamation me-2"></i>
                <span id="errorMessage">Something went wrong. Please try again.</span>
              </div>

              <button type="submit" class="btn-submit mt-3" id="submitBtn">
                Send Message <i class="fa-solid fa-paper-plane ms-2"></i>
              </button>
            </form>
          </div>
        </div>

      </div>
    </div>
  </section>

  <!-- Bootstrap JS -->
  <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>

  <%-- Store context path in a JS variable so contact.js can use it --%>
  <script>
    // The context path is the prefix for all URLs in this app.
    // e.g., if deployed at /ApexAura, contextPath = "/ApexAura"
    // If deployed at root, contextPath = ""
    const APP_CONTEXT_PATH = "<%= request.getContextPath() %>";
  </script>

  <!-- Our updated contact JS (connects fetch() to the backend) -->
  <script src="js/contact.js"></script>
</body>
</html>

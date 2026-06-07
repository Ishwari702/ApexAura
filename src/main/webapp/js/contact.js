/**
 * ============================================================
 *  contact.js — Frontend-to-Backend Bridge
 * ============================================================
 *
 *  PURPOSE:
 *  This script connects the ApexAura contact form to the
 *  Java Servlet backend using the browser's fetch() API.
 *
 *  HOW IT WORKS:
 *  1. User fills the form and clicks "Send Message".
 *  2. JavaScript intercepts the form submit event.
 *  3. Client-side validation runs first (fast, no network needed).
 *  4. If valid, data is sent to the Servlet via fetch() (HTTP POST).
 *  5. Servlet validates again, saves to MySQL, returns JSON.
 *  6. JavaScript reads the JSON and shows success or error message.
 *
 *  WHY FETCH() instead of traditional form POST?
 *  - No full page reload — smoother user experience.
 *  - We can show inline success/error messages.
 *  - Decouples the frontend from the backend URL structure.
 *
 *  APP_CONTEXT_PATH is set in contact.jsp as a <script> variable.
 *  It equals the servlet context path (e.g., "/ApexAura" or "").
 * ============================================================
 */

document.addEventListener("DOMContentLoaded", () => {

  // ── Get references to all form elements ──────────────────────────────────
  const contactForm = document.getElementById("contactForm");
  if (!contactForm) return; // Guard: exit if form not found on this page

  const fields = {
    name:    { el: document.getElementById("name"),    label: "Full Name" },
    email:   { el: document.getElementById("email"),   label: "Email Address" },
    phone:   { el: document.getElementById("phone"),   label: "Phone Number" },
    service: { el: document.getElementById("service"), label: "Service" },
    message: { el: document.getElementById("message"), label: "Project Description" },
  };

  const submitBtn      = document.getElementById("submitBtn");
  const successBanner  = document.getElementById("formSuccess");
  const errorBanner    = document.getElementById("formError");
  const successMessage = document.getElementById("successMessage");
  const errorMessage   = document.getElementById("errorMessage");

  // ── Validation helpers ────────────────────────────────────────────────────
  const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
  const phoneRegex = /^[\+]?[\d\s\-\(\)]{8,20}$/;

  /** Shows an error message below a field */
  function showError(key, msg) {
    const errEl = document.getElementById(key + "Error");
    if (errEl) { errEl.textContent = msg; errEl.classList.add("visible"); }
    if (fields[key].el) fields[key].el.classList.add("is-invalid");
  }

  /** Clears any error state on a field */
  function clearError(key) {
    const errEl = document.getElementById(key + "Error");
    if (errEl) errEl.classList.remove("visible");
    if (fields[key].el) {
      fields[key].el.classList.remove("is-invalid");
      fields[key].el.classList.add("is-valid");
    }
  }

  /** Validates a single field. Returns true if valid. */
  function validateField(key) {
    const val = fields[key].el.value.trim();
    if (!val) { showError(key, fields[key].label + " is required."); return false; }
    if (key === "email" && !emailRegex.test(val)) {
      showError(key, "Please enter a valid email address."); return false;
    }
    if (key === "phone" && !phoneRegex.test(val)) {
      showError(key, "Please enter a valid phone number."); return false;
    }
    if (key === "message" && val.length < 20) {
      showError(key, "Please provide at least 20 characters."); return false;
    }
    clearError(key);
    return true;
  }

  // ── Live validation (on blur and on re-type after error) ───────────────────
  Object.keys(fields).forEach(key => {
    if (!fields[key].el) return;
    fields[key].el.addEventListener("blur", () => validateField(key));
    fields[key].el.addEventListener("input", () => {
      if (fields[key].el.classList.contains("is-invalid")) validateField(key);
    });
  });

  // ── Form Submit ────────────────────────────────────────────────────────────
  contactForm.addEventListener("submit", async (e) => {
    e.preventDefault(); // Stop traditional form submission (page reload)

    // Hide any previous feedback banners
    hideFeedback();

    // Step 1: Client-side validation — check all fields
    let allValid = true;
    Object.keys(fields).forEach(key => {
      if (!validateField(key)) allValid = false;
    });

    if (!allValid) return; // Stop if any field is invalid

    // Step 2: Build form data payload
    // URLSearchParams encodes data as application/x-www-form-urlencoded
    // which is what request.getParameter() reads on the Servlet side.
    const formData = new URLSearchParams({
      name:    fields.name.el.value.trim(),
      email:   fields.email.el.value.trim(),
      phone:   fields.phone.el.value.trim(),
      service: fields.service.el.value.trim(),
      message: fields.message.el.value.trim(),
    });

    // Step 3: Show loading state on the button
    setLoading(true);

    try {
      // ── Step 4: Send POST request to the Servlet ──────────────────────────
      //
      // ENDPOINT: POST /ContactServlet
      //   (APP_CONTEXT_PATH is set in contact.jsp, e.g. "/ApexAura")
      //
      // fetch() returns a Promise → we use async/await for cleaner code.
      // await pauses execution here until the server responds.
      //
      // Without async/await, you'd write:
      //   fetch(url, options).then(res => res.json()).then(data => { ... })
      //
      const response = await fetch("ContactServlet", 
		{
          method: "POST",
          headers: {
            // Tells the Servlet how the body is encoded
            // Must match what request.getParameter() expects
            "Content-Type": "application/x-www-form-urlencoded",
          },
          body: formData.toString(),
        }
      );

      // ── Step 5: Parse the JSON response ───────────────────────────────────
      // response.json() reads the body as JSON and returns a JavaScript object.
      // Our Servlet returns: { "status": "ok", "message": "..." }
    //  const data = await response.json();

	let data;
	try {
	  data = await response.json();
	} catch (e) {
	  console.error("Backend did not return JSON", e);
	  showError_("Server returned invalid response");
	  setLoading(false);
	  return;
	}
      // ── Step 6: Handle the response ───────────────────────────────────────
      if (response.ok && data.status === "ok") {
        // SUCCESS — show the success banner, reset the form
        showSuccess(data.message || "Your inquiry has been received!");
        contactForm.reset();
        // Remove is-valid classes left by live validation
        Object.keys(fields).forEach(k => {
          if (fields[k].el) {
            fields[k].el.classList.remove("is-valid", "is-invalid");
          }
        });
        console.log("[ApexAura] New inquiry saved with ID:", data.id);
      } else {
        // SERVER ERROR (400 or 500) — show the error message from the server
        showError_("Server validation error: " + (data.message || "Please check your inputs."));
      }

    } catch (networkError) {
      // NETWORK ERROR — Servlet not running, no internet, CORS issue, etc.
      console.error("[ApexAura] Network error:", networkError);
      showError_(
        "Could not connect to the server. " +
        "Please ensure Tomcat is running and try again."
      );
    } finally {
      // Always restore the button, whether success or error
      setLoading(false);
    }
  });

  // ── UI Helper Functions ────────────────────────────────────────────────────

  /** Toggle button loading state */
  function setLoading(isLoading) {
    if (!submitBtn) return;
    if (isLoading) {
      submitBtn.disabled = true;
      submitBtn.innerHTML = '<span class="spinner"></span> Sending…';
    } else {
      submitBtn.disabled = false;
      submitBtn.innerHTML = 'Send Message <i class="fa-solid fa-paper-plane ms-2"></i>';
    }
  }

  /** Show the green success banner */
  function showSuccess(msg) {
    if (successMessage) successMessage.textContent = msg;
    if (successBanner) {
      successBanner.style.display = "flex";
      // Auto-hide after 8 seconds
      setTimeout(() => { successBanner.style.display = "none"; }, 8000);
    }
  }

  /** Show the red error banner (renamed to avoid conflict with validateField's showError) */
  function showError_(msg) {
    if (errorMessage) errorMessage.textContent = msg;
    if (errorBanner) {
      errorBanner.style.display = "flex";
      setTimeout(() => { errorBanner.style.display = "none"; }, 8000);
    }
  }

  /** Hide both banners */
  function hideFeedback() {
    if (successBanner) successBanner.style.display = "none";
    if (errorBanner)   errorBanner.style.display   = "none";
  }

});

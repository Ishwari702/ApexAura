package model;

import java.sql.Timestamp;

/**
 * ============================================================
 *  Contact.java — The Model (Data Object)
 * ============================================================
 *
 *  PURPOSE:
 *  This class is a simple Java Bean (POJO - Plain Old Java Object).
 *  It represents ONE row from the 'contacts' database table.
 *
 *  In the MVC (Model-View-Controller) pattern:
 *  - MODEL (this file)  → holds the data
 *  - VIEW  (JSP files)  → displays the data
 *  - CONTROLLER (Servlet) → receives requests, talks to DAO, sends data to view
 *
 *  Each field in this class maps directly to a column in the MySQL table.
 *
 *  HOW IT WORKS:
 *  1. A user submits the contact form.
 *  2. The Servlet reads the form fields and creates a Contact object.
 *  3. The Contact object is passed to the DAO to be saved to MySQL.
 *  4. To display inquiries, the DAO returns a List<Contact> to the Servlet.
 *  5. The Servlet puts the List in the request and forwards to admin.jsp.
 * ============================================================
 */
public class Contact {

    // ── Fields (match DB column names) ────────────────────────────────────────
    private int id;             // AUTO_INCREMENT primary key from MySQL
    private String name;        // Full name of the inquirer
    private String email;       // Email address
    private String phone;       // Phone number
    private String service;     // Service category selected
    private String message;     // Project description / message
    private Timestamp createdAt; // Timestamp auto-set by MySQL on INSERT

    // ── Constructors ───────────────────────────────────────────────────────────

    /**
     * Default no-argument constructor.
     * Required by many frameworks; also useful when building an object field-by-field.
     */
    public Contact() {}

    /**
     * Constructor used when creating a NEW contact from form data.
     * We don't pass id or createdAt — MySQL sets those automatically.
     */
    public Contact(String name, String email, String phone, String service, String message) {
        this.name    = name;
        this.email   = email;
        this.phone   = phone;
        this.service = service;
        this.message = message;
    }

    /**
     * Full constructor used when READING from the database.
     * MySQL provides all fields including id and created_at.
     */
    public Contact(int id, String name, String email, String phone,
                   String service, String message, Timestamp createdAt) {
        this.id        = id;
        this.name      = name;
        this.email     = email;
        this.phone     = phone;
        this.service   = service;
        this.message   = message;
        this.createdAt = createdAt;
    }

    // ── Getters (read values) ──────────────────────────────────────────────────
    // JSP pages call these via ${contact.name}, ${contact.email}, etc.

    public int getId()              { return id; }
    public String getName()         { return name; }
    public String getEmail()        { return email; }
    public String getPhone()        { return phone; }
    public String getService()      { return service; }
    public String getMessage()      { return message; }
    public Timestamp getCreatedAt() { return createdAt; }

    // ── Setters (write values) ─────────────────────────────────────────────────
    // Used by the Servlet when populating this object from form data.

    public void setId(int id)                   { this.id = id; }
    public void setName(String name)            { this.name = name; }
    public void setEmail(String email)          { this.email = email; }
    public void setPhone(String phone)          { this.phone = phone; }
    public void setService(String service)      { this.service = service; }
    public void setMessage(String message)      { this.message = message; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }

    /**
     * toString() is useful for debugging — print a Contact object to the console.
     * Example: System.out.println(contact);
     */
    @Override
    public String toString() {
        return "Contact{" +
               "id=" + id +
               ", name='" + name + '\'' +
               ", email='" + email + '\'' +
               ", phone='" + phone + '\'' +
               ", service='" + service + '\'' +
               ", createdAt=" + createdAt +
               '}';
    }
}

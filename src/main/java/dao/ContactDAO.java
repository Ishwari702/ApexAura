package dao;

import model.Contact;
import util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * ============================================================
 *  ContactDAO.java — Data Access Object (DAO)
 * ============================================================
 *
 *  PURPOSE:
 *  The DAO layer is the ONLY part of your application that
 *  talks to the database. It contains all SQL queries.
 *
 *  WHY DAO PATTERN?
 *  Imagine you decide to switch from MySQL to PostgreSQL later.
 *  With the DAO pattern, you only change THIS file. The Servlet
 *  and JSP pages don't need to change at all. This separation
 *  of concerns makes code maintainable and testable.
 *
 *  METHODS IN THIS CLASS:
 *  1. insertContact(Contact)     → INSERT a new inquiry into the DB
 *  2. getAllContacts()            → SELECT all inquiries (admin view)
 *  3. deleteContact(int id)      → DELETE a single inquiry by its id
 *  4. getContactById(int id)     → SELECT one inquiry (future use)
 *
 *  KEY JDBC CONCEPTS (beginner explanation):
 *
 *  ① Connection:
 *     Represents a live session with the database.
 *     Like opening a phone call to MySQL.
 *
 *  ② PreparedStatement (vs Statement):
 *     PreparedStatement is ALWAYS preferred over Statement.
 *     Reason 1 — SQL Injection prevention:
 *       Statement:        "INSERT INTO contacts WHERE name = '" + userInput + "'"
 *       If userInput is:  "'; DROP TABLE contacts; --"
 *       Your table is gone! PreparedStatement uses ? placeholders which
 *       are escaped automatically, making injection impossible.
 *     Reason 2 — Performance: The SQL is pre-compiled by MySQL.
 *
 *  ③ ResultSet:
 *     The table of rows returned by a SELECT query.
 *     rs.next() moves a cursor to the next row (returns false when done).
 *     rs.getString("name") reads the "name" column of the current row.
 *
 *  ④ try-with-resources:
 *     Syntax: try (Connection conn = ...; PreparedStatement ps = ...) { }
 *     Java automatically calls conn.close() and ps.close() even if an
 *     exception is thrown. This prevents resource/connection leaks.
 * ============================================================
 */
public class ContactDAO {

    // ── SQL Queries ────────────────────────────────────────────────────────────
    // Defined as constants so they're easy to find and modify.
    // The ? characters are placeholders — values set via setString(), setInt(), etc.

    private static final String SQL_INSERT =
        "INSERT INTO contacts (name, email, phone, service, message) VALUES (?, ?, ?, ?, ?)";

    private static final String SQL_SELECT_ALL =
        "SELECT id, name, email, phone, service, message, created_at " +
        "FROM contacts ORDER BY created_at DESC";

    private static final String SQL_SELECT_BY_ID =
        "SELECT id, name, email, phone, service, message, created_at " +
        "FROM contacts WHERE id = ?";

    private static final String SQL_DELETE =
        "DELETE FROM contacts WHERE id = ?";

    // ── 1. INSERT ──────────────────────────────────────────────────────────────

    /**
     * Saves a new Contact inquiry to the database.
     *
     * HOW PreparedStatement works here:
     *   ps.setString(1, contact.getName())  → replaces the 1st ? with the name
     *   ps.setString(2, contact.getEmail()) → replaces the 2nd ? with the email
     *   ... and so on.
     *
     * ps.executeUpdate() sends the INSERT to MySQL.
     * It returns the number of rows affected (should be 1 for an INSERT).
     *
     * Statement.RETURN_GENERATED_KEYS tells MySQL to give us back the
     * AUTO_INCREMENT id that was just assigned to our new row.
     *
     * @param contact  A Contact object with form data (id and createdAt are not set)
     * @return  true if the INSERT succeeded, false otherwise
     */
    public boolean insertContact(Contact contact) {
        // try-with-resources: conn and ps are automatically closed after the block
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(SQL_INSERT, Statement.RETURN_GENERATED_KEYS)) {

            // Bind form values to the ? placeholders (index starts at 1)
            ps.setString(1, contact.getName());
            ps.setString(2, contact.getEmail());
            ps.setString(3, contact.getPhone());
            ps.setString(4, contact.getService());
            ps.setString(5, contact.getMessage());

            // Execute the INSERT statement
            int rowsAffected = ps.executeUpdate();

            if (rowsAffected > 0) {
                // Retrieve the auto-generated id and set it on our Contact object
                try (ResultSet generatedKeys = ps.getGeneratedKeys()) {
                    if (generatedKeys.next()) {
                        int generatedId = generatedKeys.getInt(1);
                        contact.setId(generatedId);
                        System.out.println("[ContactDAO] New contact inserted with ID: " + generatedId);
                    }
                }
                return true;
            }

        } catch (SQLException e) {
        	System.err.println("[ContactDAO] FULL ERROR:");
        	e.printStackTrace();
        	}

        return false; // Something went wrong
    }

    // ── 2. SELECT ALL ──────────────────────────────────────────────────────────

    /**
     * Retrieves ALL inquiries from the database, newest first.
     *
     * HOW ResultSet works here:
     *   rs.next() advances to the first row (returns false if no rows).
     *   Each loop iteration: read columns → build Contact → add to list.
     *
     * We use column names (e.g., rs.getString("name")) rather than
     * column index numbers (e.g., rs.getString(2)) for readability.
     *
     * @return  A List of Contact objects (empty list if no data, never null)
     */
    public List<Contact> getAllContacts() {
        List<Contact> contacts = new ArrayList<>();

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(SQL_SELECT_ALL);
             ResultSet rs = ps.executeQuery()) {  // executeQuery() for SELECT statements

            // Iterate over every row in the ResultSet
            while (rs.next()) {
                // Map each column to the corresponding Contact field
                Contact contact = new Contact(
                    rs.getInt("id"),
                    rs.getString("name"),
                    rs.getString("email"),
                    rs.getString("phone"),
                    rs.getString("service"),
                    rs.getString("message"),
                    rs.getTimestamp("created_at")
                );
                contacts.add(contact);
            }

            System.out.println("[ContactDAO] Fetched " + contacts.size() + " contacts.");

        } catch (SQLException e) {
            System.err.println("[ContactDAO] ERROR in getAllContacts: " + e.getMessage());
            e.printStackTrace();
        }

        return contacts; // Returns an empty list if there was an error
    }

    // ── 3. DELETE ──────────────────────────────────────────────────────────────

    /**
     * Deletes a single inquiry from the database by its primary key.
     *
     * The WHERE id = ? clause ensures we delete exactly ONE row.
     * This is why PreparedStatement with a ? placeholder is critical.
     *
     * @param id  The primary key of the contact to delete
     * @return  true if a row was deleted, false if id was not found
     */
    public boolean deleteContact(int id) {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(SQL_DELETE)) {

            // Bind the id to the WHERE clause placeholder
            ps.setInt(1, id);

            int rowsAffected = ps.executeUpdate();
            System.out.println("[ContactDAO] Deleted contact ID: " + id + " | Rows affected: " + rowsAffected);
            return rowsAffected > 0;

        } catch (SQLException e) {
            System.err.println("[ContactDAO] ERROR in deleteContact: " + e.getMessage());
            e.printStackTrace();
        }

        return false;
    }

    // ── 4. SELECT BY ID ───────────────────────────────────────────────────────

    /**
     * Retrieves a single inquiry by its primary key.
     * Returns null if no record with that id exists.
     *
     * @param id  The primary key to search for
     * @return  A Contact object, or null if not found
     */
    public Contact getContactById(int id) {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(SQL_SELECT_BY_ID)) {

            ps.setInt(1, id);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {  // Use if(), not while(), since we expect at most 1 row
                    return new Contact(
                        rs.getInt("id"),
                        rs.getString("name"),
                        rs.getString("email"),
                        rs.getString("phone"),
                        rs.getString("service"),
                        rs.getString("message"),
                        rs.getTimestamp("created_at")
                    );
                }
            }

        }catch (SQLException e) {
        	System.err.println("❌ ERROR in getContactById");
            System.err.println("SQLState: " + e.getSQLState());
            System.err.println("ErrorCode: " + e.getErrorCode());
            e.printStackTrace();
        }

        return null; // Not found
    }
}

package util;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

/**
 * ============================================================
 *  DBConnection.java — Database Connection Utility
 * ============================================================
 *
 *  PURPOSE:
 *  This class provides a single reusable method to get a
 *  database connection to MySQL.
 *
 *  CONCEPTS COVERED:
 *  - JDBC DriverManager
 *  - Loading the MySQL JDBC Driver
 *  - Connection URL format
 *  - Why we use a utility class instead of repeating connection code
 *
 *  HOW JDBC WORKS (for beginners):
 *  JDBC (Java Database Connectivity) is Java's standard API for
 *  talking to databases. To use it:
 *
 *  1. DRIVER: Load the MySQL JDBC driver class (mysql-connector-java.jar)
 *     This registers the driver with Java's DriverManager.
 *
 *  2. URL: Provide a connection string in this format:
 *     jdbc:mysql://HOST:PORT/DATABASE_NAME?options
 *
 *  3. CREDENTIALS: Pass username and password.
 *
 *  4. CONNECTION: DriverManager.getConnection() returns a Connection object.
 *     This Connection is a live socket to the MySQL server.
 *     It MUST be closed after use (see try-with-resources in DAO).
 *
 *  ⚠ IMPORTANT FOR PRODUCTION:
 *  In a real project, these values should be stored in:
 *  - Environment variables (OS-level)
 *  - context.xml (Tomcat-specific config)
 *  - A .properties file outside the WAR
 *  NEVER hard-code production credentials in Java source code.
 *  These values are fine for learning/development.
 * ============================================================
 */
public class DBConnection {

    // ── Configuration Constants ────────────────────────────────────────────────

    /** The fully qualified class name of the MySQL JDBC driver */
    private static final String DRIVER_CLASS = "com.mysql.cj.jdbc.Driver";

    /**
     * JDBC URL breakdown:
     *  jdbc:mysql://          → protocol (JDBC over MySQL)
     *  localhost              → MySQL server host (use IP or hostname in production)
     *  :3306                  → MySQL default port
     *  /apexaura_db           → the database name (must match schema.sql)
     *
     *  Query parameters (after ?):
     *  useSSL=false           → disable SSL for local dev (enable in production)
     *  serverTimezone=Asia/Kolkata → required by newer MySQL JDBC drivers
     *  allowPublicKeyRetrieval=true → needed for MySQL 8+ authentication
     *  characterEncoding=UTF-8 → ensure UTF-8 for all text
     */
    private static final String DB_URL =
        "jdbc:mysql://localhost:3306/apexaura_db" +
        "?useSSL=false" +
        "&serverTimezone=Asia/Kolkata" +
        "&allowPublicKeyRetrieval=true" +
        "&characterEncoding=UTF-8";

    /** MySQL username — change to your MySQL username */
    private static final String DB_USER = "root";

    /** MySQL password — change to your MySQL root password */
    private static final String DB_PASSWORD = "Root@123";

    // ── Static Initializer ─────────────────────────────────────────────────────
    // This block runs ONCE when the class is first loaded.
    // It registers the MySQL JDBC driver with Java's DriverManager.
    static {
        try {
            Class.forName(DRIVER_CLASS);
            System.out.println("[DBConnection] MySQL JDBC Driver registered successfully.");
        } catch (ClassNotFoundException e) {
            // This happens if mysql-connector-java.jar is not in the classpath
            System.err.println("[DBConnection] ERROR: MySQL JDBC Driver not found!");
            System.err.println("Solution: Add mysql-connector-java-8.x.x.jar to WEB-INF/lib/");
            throw new RuntimeException("MySQL JDBC Driver not found", e);
        }
    }

    /**
     * Returns a new Connection to the MySQL database.
     *
     * IMPORTANT: The caller is responsible for CLOSING this connection.
     * Always use try-with-resources:
     *
     *   try (Connection conn = DBConnection.getConnection()) {
     *       // ... use conn ...
     *   }  // conn.close() is called automatically here
     *
     * @return  A live Connection to apexaura_db
     * @throws  SQLException if the connection cannot be established
     */
    public static Connection getConnection() throws SQLException {
        Connection conn = DriverManager.getConnection(DB_URL, DB_USER, DB_PASSWORD);
        System.out.println("[DBConnection] New connection obtained from DriverManager.");
        return conn;
    }

    /**
     * Private constructor prevents anyone from instantiating this class.
     * All methods are static, so you call DBConnection.getConnection()
     * directly, never new DBConnection().
     */
    private DBConnection() {}
}

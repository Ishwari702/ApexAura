# ApexAura Backend — Complete Guide
### Java Servlet + JDBC + MySQL + Apache Tomcat

> **Educational Project**: This backend is designed to teach **Advanced Java** concepts through a real-world digital agency website. Every file is heavily commented to explain the *why*, not just the *what*.

---

## 📁 Project Structure

```
ApexAura-Backend/
│
├── pom.xml                          ← Maven build file (dependencies, packaging)
├── database/
│   └── schema.sql                   ← MySQL setup: CREATE TABLE + sample data
│
└── src/
    └── main/
        ├── java/
        │   ├── controller/
        │   │   └── ContactServlet.java  ← [CONTROLLER] HTTP handler (doGet, doPost)
        │   ├── dao/
        │   │   └── ContactDAO.java      ← [DATA LAYER] All SQL queries via JDBC
        │   ├── model/
        │   │   └── Contact.java         ← [MODEL] Java Bean matching DB table
        │   └── util/
        │       └── DBConnection.java    ← [UTILITY] JDBC connection factory
        │
        └── webapp/
            ├── contact.jsp              ← [VIEW] User-facing contact form
            ├── admin.jsp                ← [VIEW] Admin panel (view + delete inquiries)
            ├── js/
            │   └── contact.js           ← [FRONTEND] fetch() → Servlet bridge
            ├── css/
            │   └── style.css            ← (copy from original ApexAura project)
            └── WEB-INF/
                └── web.xml              ← [CONFIG] Servlet URL mappings, error pages
```

---

## 🏛️ Architecture: MVC Pattern

```
Browser
  │
  │  HTTP POST /ContactServlet  (form submit)
  ▼
┌─────────────────────────────┐
│   ContactServlet.java        │  ← CONTROLLER
│   (controller package)       │     Reads request params
│                              │     Calls DAO
│                              │     Sends JSON response
└────────────┬────────────────┘
             │
             │  contactDAO.insertContact(contact)
             ▼
┌─────────────────────────────┐
│   ContactDAO.java            │  ← DATA ACCESS LAYER
│   (dao package)              │     Holds all SQL queries
│                              │     Uses PreparedStatement
│                              │     Returns Contact objects
└────────────┬────────────────┘
             │
             │  DBConnection.getConnection()
             ▼
┌─────────────────────────────┐
│   DBConnection.java          │  ← UTILITY
│   (util package)             │     DriverManager.getConnection()
│                              │     Returns java.sql.Connection
└────────────┬────────────────┘
             │
             │  JDBC over TCP
             ▼
┌─────────────────────────────┐
│   MySQL Server               │  ← DATABASE
│   apexaura_db.contacts       │     Stores all inquiries
└─────────────────────────────┘
```

---

## 🗃️ Database Setup

### Step 1: Open MySQL
```bash
mysql -u root -p
```

### Step 2: Run the schema file
```sql
SOURCE /path/to/ApexAura-Backend/database/schema.sql;
```
Or paste it directly into MySQL Workbench / DBeaver.

### Step 3: Verify
```sql
USE apexaura_db;
SELECT * FROM contacts;
-- Should show 5 sample rows
```

### Table Structure
```
contacts
├── id          INT AUTO_INCREMENT PRIMARY KEY
├── name        VARCHAR(100) NOT NULL
├── email       VARCHAR(150) NOT NULL
├── phone       VARCHAR(20) NOT NULL
├── service     VARCHAR(50) NOT NULL
├── message     TEXT NOT NULL
└── created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP
```

---

## ⚙️ Configure Your Database Password

Open `src/main/java/util/DBConnection.java` and update:

```java
private static final String DB_USER     = "root";           // Your MySQL username
private static final String DB_PASSWORD = "your_password";  // Your MySQL password
```

> ⚠️ In production, use environment variables or Tomcat's `context.xml` for credentials. Never commit passwords to version control.

---

## 🔨 Build the Project

### Prerequisites
- Java 17+ (check: `java -version`)
- Maven 3.8+ (check: `mvn -version`)
- MySQL 8.0+
- Apache Tomcat 10.1+

### Build
```bash
cd ApexAura-Backend
mvn clean package
```
This creates: `target/ApexAura.war`

---

## 🚀 Deploy to Tomcat

### Method 1: Manual WAR Copy
```bash
# Copy the WAR to Tomcat's webapps folder
cp target/ApexAura.war /path/to/apache-tomcat-10.x/webapps/

# Start Tomcat (if not running)
./apache-tomcat-10.x/bin/startup.sh       # Linux/Mac
apache-tomcat-10.x\bin\startup.bat        # Windows
```
Tomcat auto-deploys the WAR. Check `logs/catalina.out` for startup messages.

### Method 2: IntelliJ IDEA
1. Run → Edit Configurations → Add New → Tomcat Server → Local
2. Deployment tab → + → Artifact → ApexAura:war
3. Application context: `/ApexAura`
4. Click Run (▶)

### Method 3: Eclipse
1. Right-click project → Run As → Run on Server
2. Select your Tomcat installation
3. Finish

---

## 🌐 Access the Application

| Page | URL |
|------|-----|
| Contact Form | `http://localhost:8080/ApexAura/contact.jsp` |
| Admin Panel | `http://localhost:8080/ApexAura/ContactServlet?action=admin` |
| API Endpoint | `POST http://localhost:8080/ApexAura/ContactServlet` |
| API (REST alias) | `POST http://localhost:8080/ApexAura/api/contact` |

---

## 🔌 API Reference

### Submit Inquiry
```
POST /ApexAura/ContactServlet
Content-Type: application/x-www-form-urlencoded

name=John+Doe&email=john@example.com&phone=%2B91+98765+43210&service=web-design&message=We+need+a+new+website+for+our+startup.
```

**Success Response (200)**
```json
{
  "status": "ok",
  "message": "Thank you! Your inquiry has been received.",
  "id": 6
}
```

**Validation Error (400)**
```json
{
  "status": "error",
  "message": "Please enter a valid email address."
}
```

### Test with curl
```bash
curl -X POST http://localhost:8080/ApexAura/ContactServlet \
  -d "name=Test User" \
  -d "email=test@example.com" \
  -d "phone=+91 98765 43210" \
  -d "service=web-design" \
  -d "message=This is a test message with more than 20 characters."
```

---

## 📚 Key Java Concepts in This Project

### 1. JDBC (Java Database Connectivity)
The standard Java API for communicating with databases.

```java
// Load driver (once, in static block)
Class.forName("com.mysql.cj.jdbc.Driver");

// Get connection
Connection conn = DriverManager.getConnection(url, user, pass);

// Prepare statement (prevents SQL injection)
PreparedStatement ps = conn.prepareStatement("INSERT INTO contacts (name) VALUES (?)");
ps.setString(1, "John");  // Replaces the ? safely

// Execute
ps.executeUpdate();  // For INSERT/UPDATE/DELETE
ResultSet rs = ps.executeQuery();  // For SELECT

// Read results
while (rs.next()) {
    String name = rs.getString("name");
}

// Always close! (try-with-resources does this automatically)
conn.close();
```

### 2. PreparedStatement vs Statement
```java
// ❌ DANGEROUS — SQL Injection possible
String sql = "SELECT * FROM contacts WHERE email = '" + email + "'";
Statement stmt = conn.createStatement();
stmt.executeQuery(sql);
// If email = "' OR '1'='1", this returns ALL rows!

// ✅ SAFE — PreparedStatement escapes inputs
PreparedStatement ps = conn.prepareStatement("SELECT * FROM contacts WHERE email = ?");
ps.setString(1, email);  // email is escaped, injection is impossible
ps.executeQuery();
```

### 3. try-with-resources (Java 7+)
```java
// Java automatically calls close() on conn and ps,
// even if an exception is thrown inside the block.
try (Connection conn = DBConnection.getConnection();
     PreparedStatement ps = conn.prepareStatement(sql)) {
    
    ps.setString(1, "value");
    ps.executeUpdate();
    
} // conn.close() and ps.close() called automatically here
// This prevents connection leaks — very important!
```

### 4. Servlet Lifecycle
```
Tomcat starts → Servlet instantiated → init() called (once)
                                              ↓
Browser request → service() → doGet() or doPost() (per request)
                                              ↓
Tomcat shuts down → destroy() called (once)
```

### 5. MVC Pattern
- **Model** (`Contact.java`) — Pure data. No business logic, no HTTP.
- **View** (`contact.jsp`, `admin.jsp`) — Presentation only. No SQL.
- **Controller** (`ContactServlet.java`) — Orchestrates. Reads request, calls DAO, sends response.
- **DAO** (`ContactDAO.java`) — Database access only. No HTTP awareness.

---

## 🔗 Frontend Integration (contact.js)

The original contact.js used a `setTimeout` placeholder. The new version uses `fetch()`:

```javascript
// Before (placeholder — no backend connection):
setTimeout(() => { showSuccessMessage(); }, 1200);

// After (real backend call):
const response = await fetch("/ApexAura/ContactServlet", {
    method: "POST",
    headers: { "Content-Type": "application/x-www-form-urlencoded" },
    body: new URLSearchParams({ name, email, phone, service, message })
});
const data = await response.json();
if (data.status === "ok") showSuccess(data.message);
```

---

## 🛡️ Security Notes (for production)

| Concern | Current (Dev) | Production Recommendation |
|---------|---------------|--------------------------|
| DB Credentials | Hard-coded in Java | Use `context.xml` or env vars |
| Admin Auth | None | Add session-based login |
| HTTPS | Off | Enable SSL in Tomcat |
| SQL Injection | Protected (PreparedStatement) | ✅ Already safe |
| XSS | Minimal | Add `c:out` escaping in JSPs |
| Input Validation | Server + Client | ✅ Both layers |

---

## 🐛 Troubleshooting

| Problem | Likely Cause | Fix |
|---------|--------------|-----|
| `ClassNotFoundException: com.mysql.cj.jdbc.Driver` | mysql-connector-j.jar missing | Run `mvn clean package` — Maven downloads it |
| `Communications link failure` | MySQL not running or wrong port | Start MySQL: `sudo systemctl start mysql` |
| `Access denied for user 'root'` | Wrong password in DBConnection.java | Update `DB_PASSWORD` |
| `HTTP 404` on `/ContactServlet` | WAR not deployed or Tomcat not started | Check `tomcat/logs/catalina.out` |
| JSTL tags not rendering | JSTL jars missing | Ensure JSTL dependency in pom.xml |
| Form submits but no data in DB | Servlet not reaching DAO | Check `catalina.out` for stack traces |

---

## 📦 JAR Dependencies (auto-downloaded by Maven)

| JAR | Purpose |
|-----|---------|
| `mysql-connector-j-8.3.0.jar` | MySQL JDBC driver |
| `jakarta.servlet.jsp.jstl-3.0.1.jar` | JSTL implementation |
| `jakarta.servlet.jsp.jstl-api-3.0.0.jar` | JSTL API |

These are all declared in `pom.xml` and downloaded automatically by `mvn clean package`.

---

## 📖 Learning Path Suggestions

After understanding this project, explore these Advanced Java topics:

1. **Connection Pooling** — Replace `DriverManager` with HikariCP or DBCP2 for performance
2. **Filters** — Add `AuthFilter.java` to protect the admin page without Spring Security
3. **Listeners** — Use `ServletContextListener` to initialize the DB connection pool on startup
4. **Transactions** — Use `conn.setAutoCommit(false)` for multi-step database operations
5. **JSTL fmt tags** — Format dates properly: `<fmt:formatDate value="${contact.createdAt}" pattern="dd MMM yyyy"/>`
6. **Session Management** — Add login with `HttpSession` and cookies

---

*Built for educational purposes. ApexAura Digital Agency — Nagpur, India.*

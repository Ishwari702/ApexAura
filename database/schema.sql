-- ============================================================
--  ApexAura Digital Agency — MySQL Database Schema
--  File: schema.sql
--  Purpose: Creates the database, table, and inserts sample data
--  Run this file once to set up the database before deploying.
-- ============================================================

-- Step 1: Create the database if it doesn't exist
CREATE DATABASE IF NOT EXISTS apexaura_db
    CHARACTER SET utf8mb4          -- Supports emojis and all Unicode characters
    COLLATE utf8mb4_unicode_ci;    -- Case-insensitive comparisons

-- Step 2: Switch to the new database
USE apexaura_db;

-- Step 3: Drop the table if it already exists (useful during development)
DROP TABLE IF EXISTS contacts;

-- Step 4: Create the contacts table
CREATE TABLE contacts (
    id          INT             NOT NULL AUTO_INCREMENT,   -- Primary key, auto-incremented
    name        VARCHAR(100)    NOT NULL,                  -- Full name of the inquirer
    email       VARCHAR(150)    NOT NULL,                  -- Email address
    phone       VARCHAR(20)     NOT NULL,                  -- Phone number (with country code)
    service     VARCHAR(50)     NOT NULL,                  -- Service they are interested in
    message     TEXT            NOT NULL,                  -- Their project description
    created_at  TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP, -- Auto-set on insert
    PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ── INDEXES ──────────────────────────────────────────────────
-- Index on email so we can quickly look up by email in the future
CREATE INDEX idx_email ON contacts (email);
-- Index on created_at so sorting by date is fast
CREATE INDEX idx_created_at ON contacts (created_at);

-- ── SAMPLE DATA ──────────────────────────────────────────────
-- Insert a few rows so the admin panel has something to show initially
INSERT INTO contacts (name, email, phone, service, message) VALUES
(
    'Riya Sharma',
    'riya.sharma@example.com',
    '+91 98765 43210',
    'web-design',
    'We are a Pune-based startup looking for a complete brand identity and responsive website. Ideally we want the project completed in 6 weeks.'
),
(
    'Arjun Mehta',
    'arjun.mehta@techfirm.in',
    '+91 87654 32109',
    'web-development',
    'We need a custom e-commerce platform with payment gateway integration (Razorpay). The product catalog has around 200 items and we need an admin dashboard.'
),
(
    'Sneha Patil',
    'sneha@patilconsulting.com',
    '+91 76543 21098',
    'digital-marketing',
    'We want to grow our social media presence and run targeted Google Ads campaigns. Our monthly budget is around ₹50,000 for ads.'
),
(
    'Vikram Nair',
    'vikram.nair@designstudio.co',
    '+91 65432 10987',
    'ui-ux',
    'We have an existing mobile app for Android and iOS and want to revamp the UX completely. The app currently has around 10,000 active users.'
),
(
    'Priya Desai',
    'priya.desai@growthco.in',
    '+91 54321 09876',
    'branding',
    'Our company is rebranding after a merger. We need a new logo, colour palette, typography system, and brand guidelines document.'
);

-- Verify the data was inserted
SELECT * FROM contacts;

-- ── HELPFUL QUERIES FOR REFERENCE ────────────────────────────
-- View all inquiries:          SELECT * FROM contacts ORDER BY created_at DESC;
-- Delete an inquiry by id:     DELETE FROM contacts WHERE id = 1;
-- Count total inquiries:       SELECT COUNT(*) FROM contacts;
-- Find by service:             SELECT * FROM contacts WHERE service = 'web-design';

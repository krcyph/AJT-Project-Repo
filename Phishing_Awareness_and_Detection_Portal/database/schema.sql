-- Phishing Detection Portal Database Schema
-- Run this in your MySQL (XAMPP phpMyAdmin or MySQL Workbench)

-- Create database
CREATE DATABASE IF NOT EXISTS phishing_detection_db;
USE phishing_detection_db;

-- Users table
CREATE TABLE IF NOT EXISTS users (
    user_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    email VARCHAR(100) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    role VARCHAR(20) NOT NULL DEFAULT 'USER',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    is_active BOOLEAN DEFAULT TRUE,
    INDEX idx_username (username),
    INDEX idx_email (email)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Reports table
CREATE TABLE IF NOT EXISTS reports (
    report_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT NOT NULL,
    url VARCHAR(2048) NOT NULL,
    note TEXT,
    score INT DEFAULT 0,
    label VARCHAR(20) DEFAULT 'PENDING',
    status VARCHAR(20) DEFAULT 'PENDING',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    INDEX idx_user_id (user_id),
    INDEX idx_label (label),
    INDEX idx_status (status),
    INDEX idx_created_at (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Domain Blacklist table
CREATE TABLE IF NOT EXISTS domain_blacklist (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    domain VARCHAR(255) NOT NULL UNIQUE,
    reason VARCHAR(500),
    added_by BIGINT,
    added_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    is_active BOOLEAN DEFAULT TRUE,
    FOREIGN KEY (added_by) REFERENCES users(user_id) ON DELETE SET NULL,
    INDEX idx_domain (domain),
    INDEX idx_is_active (is_active)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Login Attempts table (for security tracking)
CREATE TABLE IF NOT EXISTS login_attempts (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL,
    ip_address VARCHAR(45),
    success BOOLEAN NOT NULL,
    attempt_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    user_agent VARCHAR(255),
    INDEX idx_username (username),
    INDEX idx_ip_address (ip_address),
    INDEX idx_attempt_time (attempt_time)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Insert default admin user (password: admin123)
-- Password hash generated using BCrypt with strength 10
INSERT INTO users (username, email, password_hash, role) VALUES
('admin', 'admin@phishguard.com', '$2a$10$N9qo8uLOickgx2ZMRZoMye1J9VZQVpqLsI4WK6z6FTLQvPqX5H.Qe', 'ADMIN');

-- Insert a test user (password: user123)
INSERT INTO users (username, email, password_hash, role) VALUES
('testuser', 'user@test.com', '$2a$10$YgZU8YvQ6cBYGQQXpLLgZ.6cqL3qL8zQ8R9NkQ9z8R9NkQ9z8R9Nk', 'USER');

-- Insert some sample blacklisted domains
INSERT INTO domain_blacklist (domain, reason, added_by) VALUES
('phishing-paypal.tk', 'Known phishing site mimicking PayPal', 1),
('secure-banking.ml', 'Fake banking login page', 1),
('verify-account.ga', 'Credential harvesting site', 1);


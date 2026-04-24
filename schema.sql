-- CorpFlow v1.0 Database Schema
-- Standard tables for users, projects, and billing.

DROP TABLE IF EXISTS billing_payment;
DROP TABLE IF EXISTS billing_address;
DROP TABLE IF EXISTS billing_details;
DROP TABLE IF EXISTS projects;
DROP TABLE IF EXISTS users;
DROP TABLE IF EXISTS tenants;

CREATE TABLE tenants (
    id SERIAL PRIMARY KEY,
    name VARCHAR(150) NOT NULL UNIQUE,
    slug VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE users (
    id SERIAL PRIMARY KEY,
    tenant_id INTEGER NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    role VARCHAR(20) NOT NULL DEFAULT 'employee' CHECK (role IN ('admin', 'manager', 'employee'))
);

ALTER TABLE users ADD CONSTRAINT users_tenant_id_id_key UNIQUE (tenant_id, id);

CREATE UNIQUE INDEX idx_users_tenant_email ON users (tenant_id, email);

CREATE TABLE compensation (
    id SERIAL PRIMARY KEY,
    user_id INTEGER NOT NULL UNIQUE REFERENCES users(id) ON DELETE CASCADE,
    tenant_id INTEGER NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    salary DECIMAL(10,2) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_compensation_tenant_id ON compensation (tenant_id);

CREATE TABLE projects (
    id SERIAL PRIMARY KEY,
    tenant_id INTEGER NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    owner_user_id INTEGER NOT NULL,
    name VARCHAR(100) NOT NULL,
    description TEXT,
    status VARCHAR(20) DEFAULT 'active',
    budget DECIMAL(12,2),
    CONSTRAINT projects_owner_user_fk FOREIGN KEY (tenant_id, owner_user_id) REFERENCES users (tenant_id, id) ON DELETE CASCADE
);

CREATE TABLE billing_address (
    id SERIAL PRIMARY KEY,
    user_id INTEGER NOT NULL UNIQUE REFERENCES users(id) ON DELETE CASCADE,
    billing_address TEXT NOT NULL
);

CREATE TABLE billing_payment (
    id SERIAL PRIMARY KEY,
    user_id INTEGER NOT NULL UNIQUE REFERENCES users(id) ON DELETE CASCADE,
    card_holder_name VARCHAR(100),
    card_last4 VARCHAR(4),
    expiry_date VARCHAR(5)
);

-- Seed Initial Data
INSERT INTO tenants (name, slug) VALUES
('Pouch.io', 'pouch'),
('Velocity', 'velocity');

INSERT INTO users (tenant_id, full_name, email, password_hash, role) VALUES
(1, 'Alice Johnson', 'alice@pouch.io', 'pbkdf2:sha256:600000$hasher$81726a', 'admin'),
(1, 'Bob Smith', 'bob@pouch.io', 'pbkdf2:sha256:600000$hasher$81726b', 'manager'),
(2, 'Charlie Davis', 'charlie@velocity.com', 'pbkdf2:sha256:600000$hasher$81726c', 'admin'),
(2, 'David Miller', 'david@velocity.com', 'pbkdf2:sha256:600000$hasher$81726d', 'employee');

INSERT INTO compensation (user_id, tenant_id, salary) VALUES
(1, 1, 125000.00),
(2, 1, 95000.00),
(3, 2, 140000.00),
(4, 2, 75000.00);

INSERT INTO projects (tenant_id, owner_user_id, name, description, status, budget) VALUES
(1, 1, 'Pouch Portal', 'Customer portal for Pouch.io', 'active', 50000.00),
(2, 3, 'Velocity Engine', 'Back-end engine for Velocity', 'active', 120000.00),
(2, 3, 'Secret R&D', null, 'inactive', 250000.00);

INSERT INTO billing_address (user_id, billing_address) VALUES
(1, '123 Tech Lane, SF'),
(3, '789 Velocity Rd, NY');

INSERT INTO billing_payment (user_id, card_holder_name, card_last4, expiry_date) VALUES
(1, 'Alice Johnson', '4242', '12/28'),
(3, 'Charlie Davis', '9182', '08/26');

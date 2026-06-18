#Run this after RDS is created.

CREATE DATABASE IF NOT EXISTS prodmysqldb;

USE prodmysqldb;

CREATE TABLE IF NOT EXISTS users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL,
    password VARCHAR(255) NOT NULL,
    email VARCHAR(100) NOT NULL
);

INSERT INTO users (username, password, email)
VALUES
('Dhiva', 'Sensitive123#', 'dhiva@example.com'),
('Arun', 'Arun123', 'arun@example.com'),
('Surya', 'Surya123', 'surya@example.com');

SELECT id, username, email FROM users;
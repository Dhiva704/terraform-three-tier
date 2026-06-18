#!/bin/bash
set -e

# Update system
dnf update -y

# Install packages
dnf install -y python3 python3-pip mariadb105

# Install Python dependencies
pip3 install flask flask-cors flask-mysql-connector

# Create application directory
mkdir -p /home/ec2-user/app

# Create Flask application
cat > /home/ec2-user/app/app.py <<EOF
from flask import Flask, jsonify
from flask_cors import CORS
import mysql.connector

app = Flask(__name__)
CORS(app)

db_config = {
    "host": "${db_host}",
    "user": "${db_user}",
    "password": "${db_password}",
    "database": "${db_name}",
    "port": 3306
}

@app.route("/health", methods=["GET"])
def health():
    return jsonify({
        "status": "healthy",
        "service": "app-server"
    }), 200

@app.route("/login", methods=["GET"])
def login():
    try:
        conn = mysql.connector.connect(**db_config)
        cursor = conn.cursor(dictionary=True)

        cursor.execute("""
            SELECT id, username, email
            FROM users
            LIMIT 1
        """)

        user = cursor.fetchone()

        cursor.close()
        conn.close()

        if user:
            return jsonify({
                "status": "success",
                "data": user
            })

        return jsonify({
            "status": "error",
            "message": "No users found"
        }), 404

    except Exception as e:
        return jsonify({
            "status": "error",
            "message": str(e)
        }), 500

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
EOF

# Wait for RDS
sleep 120

# Create DB initialization script
cat > /home/ec2-user/app/init-db.sql <<EOF
CREATE DATABASE IF NOT EXISTS ${db_name};

USE ${db_name};

CREATE TABLE IF NOT EXISTS users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL,
    password VARCHAR(255) NOT NULL,
    email VARCHAR(100) NOT NULL
);

INSERT INTO users (username,password,email)
SELECT 'Dhiva','Sensitive123#','dhiva@example.com'
WHERE NOT EXISTS (
    SELECT 1 FROM users WHERE username='Dhiva'
);

INSERT INTO users (username,password,email)
SELECT 'Arun','Arun123','arun@example.com'
WHERE NOT EXISTS (
    SELECT 1 FROM users WHERE username='Arun'
);

INSERT INTO users (username,password,email)
SELECT 'Surya','Surya123','surya@example.com'
WHERE NOT EXISTS (
    SELECT 1 FROM users WHERE username='Surya'
);
EOF

# Retry DB initialization
for i in {1..20}
do
    mysql \
      -h ${db_host} \
      -u ${db_user} \
      -p${db_password} \
      < /home/ec2-user/app/init-db.sql && break

    echo "Waiting for RDS..."
    sleep 30
done

# Create systemd service
cat > /etc/systemd/system/flask-app.service <<EOF
[Unit]
Description=Flask Application
After=network.target

[Service]
User=ec2-user
WorkingDirectory=/home/ec2-user/app
ExecStart=/usr/bin/python3 /home/ec2-user/app/app.py
Restart=always
RestartSec=5

[Install]
WantedBy=multi-user.target
EOF

# Permissions
chown -R ec2-user:ec2-user /home/ec2-user/app

# Enable service
systemctl daemon-reload
systemctl enable flask-app
systemctl restart flask-app
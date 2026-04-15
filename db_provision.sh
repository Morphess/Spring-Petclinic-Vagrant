#!/usr/bin/env bash
set -e

echo "[INFO] Updating packages..."
sudo apt-get clean
sudo apt-get update

echo "[INFO] Installing MySQL..."
sudo DEBIAN_FRONTEND=noninteractive apt-get install -y mysql-server

echo "[INFO] Configuring MySQL bind-address..."
sudo sed -i "s/^bind-address.*/bind-address = ${DB_HOST_IP}/" /etc/mysql/mysql.conf.d/mysqld.cnf

echo "[INFO] Starting and enabling MySQL..."
sudo systemctl restart mysql
sudo systemctl enable mysql

echo "[INFO] Creating database and user..."
sudo mysql <<EOF
CREATE DATABASE IF NOT EXISTS \`${DB_NAME}\`;
CREATE USER IF NOT EXISTS '${DB_USER}'@'192.168.56.%' IDENTIFIED BY '${DB_PASS}';
GRANT ALL PRIVILEGES ON \`${DB_NAME}\`.* TO '${DB_USER}'@'192.168.56.%';
FLUSH PRIVILEGES;
EOF

echo "[INFO] Database provisioning completed."

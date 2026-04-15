#!/usr/bin/env bash
set -e

echo "[INFO] Updating packages..."
sudo apt-get clean
sudo apt-get update

echo "[INFO] Installing dependencies..."
sudo apt-get install -y openjdk-17-jdk git curl

echo "[INFO] Creating application user..."
if ! id -u "${APP_USER}" >/dev/null 2>&1; then
  sudo useradd -m -s /bin/bash "${APP_USER}"
fi

echo "[INFO] Preparing directories..."
sudo mkdir -p "${PROJECT_DIR}"
sudo mkdir -p "${APP_DIR}"
sudo chown -R "${APP_USER}:${APP_USER}" "${PROJECT_DIR}" "${APP_DIR}"

echo "[INFO] Cloning repository..."
if [ ! -d "${PROJECT_DIR}/.git" ]; then
  sudo -u "${APP_USER}" git clone https://github.com/spring-projects/spring-petclinic.git "${PROJECT_DIR}"
fi

echo "[INFO] Building application..."
cd "${PROJECT_DIR}"
sudo -u "${APP_USER}" chmod +x mvnw
sudo -u "${APP_USER}" ./mvnw clean package

echo "[INFO] Copying jar file..."
JAR_FILE=$(find target -maxdepth 1 -name "*.jar" ! -name "original-*.jar" | head -n 1)
sudo cp "${JAR_FILE}" "${APP_DIR}/petclinic.jar"
sudo chown "${APP_USER}:${APP_USER}" "${APP_DIR}/petclinic.jar"

echo "[INFO] Creating systemd service..."
cat <<EOF | sudo tee /etc/systemd/system/petclinic.service
[Unit]
Description=Spring PetClinic
After=network.target

[Service]
User=${APP_USER}
WorkingDirectory=${APP_DIR}
Environment=SPRING_PROFILES_ACTIVE=mysql
Environment=MYSQL_URL=jdbc:mysql://${DB_HOST}:${DB_PORT}/${DB_NAME}?useSSL=false&allowPublicKeyRetrieval=true
Environment=MYSQL_USER=${DB_USER}
Environment=MYSQL_PASS=${DB_PASS}
ExecStart=/usr/bin/java -jar ${APP_DIR}/petclinic.jar
Restart=always
SuccessExitStatus=143

[Install]
WantedBy=multi-user.target
EOF

echo "[INFO] Starting application service..."
sudo systemctl daemon-reload
sudo systemctl enable petclinic
sudo systemctl restart petclinic

echo "[INFO] Application provisioning completed."

#!/bin/bash

# 01-WEB: Setup Nginx and RoboShop Frontend

# Exit immediately if a command fails
set -e

# Install Nginx
echo "Installing Nginx..."
yum install nginx -y

# Enable and start Nginx service
echo "Starting and enabling Nginx..."
systemctl enable nginx
systemctl start nginx

# Remove default content
echo "Removing default content..."
rm -rf /usr/share/nginx/html/*

# Download frontend content
echo "Downloading RoboShop frontend..."
curl -o /tmp/web.zip https://roboshop-builds.s3.amazonaws.com/web.zip

# Extract frontend content
echo "Extracting frontend content..."
cd /usr/share/nginx/html
unzip /tmp/web.zip

# Create Nginx reverse proxy configuration
echo "Creating Nginx reverse proxy config..."
cat <<EOL >/etc/nginx/default.d/roboshop.conf
proxy_http_version 1.1;

location /images/ {
    expires 5s;
    root /usr/share/nginx/html;
    try_files \$uri /images/placeholder.jpg;
}

location /api/catalogue/ { proxy_pass http://<COMPONENT_IP>:8080/; }
location /api/user/ { proxy_pass http://<COMPONENT_IP>:8080/; }
location /api/cart/ { proxy_pass http://<COMPONENT_IP>:8080/; }
location /api/shipping/ { proxy_pass http://<COMPONENT_IP>:8080/; }
location /api/payment/ { proxy_pass http://<COMPONENT_IP>:8080/; }

location /health {
    stub_status on;
    access_log off;
}
EOL

# Restart Nginx to apply changes
echo "Restarting Nginx..."
systemctl restart nginx

echo "RoboShop Web setup completed!"

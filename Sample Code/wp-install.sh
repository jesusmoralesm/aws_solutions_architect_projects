#!/bin/bash

# Variables
DB_NAME=wordpress
DB_USER=wordpress
DB_PASSWORD='your password here'
PHP_VERSION=php8.3

# Update system
sudo dnf upgrade --releasever=latest -y
echo latest | sudo tee /etc/dnf/vars/releasever

# Install Apache
sudo dnf install -y httpd mod_ssl mod_fcgid
sudo systemctl enable --now httpd

# Install PHP and extensions
sudo dnf install -y $PHP_VERSION $PHP_VERSION-{cli,fpm,opcache,mysqlnd,gd,intl,zip,bcmath,soap}
sudo dnf install -y $PHP_VERSION-pecl-{apcu,igbinary,msgpack,redis6}
sudo systemctl enable --now php-fpm

# Compile Imagick extension
sudo dnf install -y php-devel php-pear gcc ImageMagick ImageMagick-devel
yes | sudo pecl install imagick
echo "extension=imagick.so" | sudo tee /etc/php.d/25-imagick.ini

# Install MariaDB
sudo dnf install -y mariadb1011-server
sudo systemctl enable --now mariadb

# Create WordPress database and user
sudo mysql -u root <<EOF
CREATE USER '$DB_USER'@'localhost' IDENTIFIED BY '$DB_PASSWORD';
CREATE DATABASE $DB_NAME CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
GRANT ALL PRIVILEGES ON $DB_NAME.* TO '$DB_USER'@'localhost';
FLUSH PRIVILEGES;
EOF

# Download and configure WordPress
cd /tmp
curl -O https://wordpress.org/latest.tar.gz
tar -xf latest.tar.gz
sudo rsync -r wordpress/ /var/www/html/
sudo chown apache:apache -R /var/www/html

# Restart services
sudo systemctl restart php-fpm
sudo systemctl restart httpd

echo "✅ WordPress installation complete. Visit your EC2 public IP to finish setup."

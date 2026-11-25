#!/bin/bash

echo "Starting FTP server..."

mkdir -p /var/run/vsftpd/empty

FTP_PASSWORD=$(cat /run/secrets/ftp_password)

if ! id ftpuser > /dev/null 2>&1; then
	echo "Creating FTP user..."

	useradd -d /var/www/html ftpuser

	echo "ftpuser:$FTP_PASSWORD" | chpasswd
fi

echo "Setting permissions..."

usermod -a -G www-data ftpuser
chmod -R g+rwX /var/www/html

echo "Configuring vsftpd..."

cat > /etc/vsftpd.conf <<EOF
listen=YES
listen_ipv6=NO

anonymous_enable=NO
local_enable=YES
write_enable=YES

local_root=/var/www/html
chroot_local_user=YES
allow_writeable_chroot=YES

pasv_enable=YES
pasv_min_port=21000
pasv_max_port=21010
EOF

echo "Starting vsftpd..."

exec vsftpd /etc/vsftpd.conf

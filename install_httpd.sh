#!/bin/bash
set -euxo pipefail

yum update -y
yum install -y httpd

cat > /var/www/html/index.html <<'HTML'
<h1>Thank you all for showing interest in this session</h1>
HTML

systemctl enable --now httpd

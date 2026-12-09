#!/bin/bash
set -e
dnf install -y python3-pip git
mkdir -p /opt/app
cd /opt/app
git clone https://github.com/REPLACE_USER/aws-well-architected-assessment.git repo
cd repo/app
pip3 install -r requirements.txt
cat > /etc/app.env << ENV
DB_HOST=REPLACE_RDS_ENDPOINT
DB_USER=admin
DB_PASSWORD=REPLACE_PASSWORD
DB_NAME=notesdb
INSTANCE_ID=$(curl -s http://169.254.169.254/latest/meta-data/instance-id)
ENV
cat > /etc/systemd/system/notesapp.service << UNIT
[Unit]
After=network.target
[Service]
WorkingDirectory=/opt/app/repo/app
EnvironmentFile=/etc/app.env
ExecStart=/usr/local/bin/gunicorn -w 2 -b 0.0.0.0:8080 app:app
Restart=always
[Install]
WantedBy=multi-user.target
UNIT
systemctl daemon-reload
systemctl enable --now notesapp
